<?php
/**
 * freelancer/project-details.php - Matches the Project Details design (freelancer view).
 * Log hours, request-revision banner, submit completed work, status history, review client.
 * Work logs and delivery reviews are persisted for database-backed projects.
 */
$user_role     = "freelancer";
$base_url      = (rtrim(dirname(dirname($_SERVER['SCRIPT_NAME'])), '/') . '/');
$active_client = "projects";

require_once __DIR__ . '/../includes/data.php';

$id = isset($_GET['id']) ? (int) $_GET['id'] : 0;
$p  = toptunity_freelancer_project($id);
$fee_percent = tt_site_project_service_fee_percent($id);

$steps   = ['Project Posted', 'Proposals Submitted', 'Freelancer Selected', 'Contract Accepted', 'Project Started', 'Work Submitted', 'Client Review', 'Completed'];
// Progress step from the real stage of the project (1 = posted ... 8 = completed)
$current = 0;
if ($p) {
    $tracking_now = toptunity_project_tracking($id);   // real stages once a contract is active
    if ($p['status'] === 'completed')                 { $current = 8; }
    elseif ($tracking_now)                            { $current = $tracking_now['current_step'] + 1; }
    elseif (in_array($p['status'], ['offer', 'waiting'], true)) { $current = 3; }   // freelancer selected
    else                                              { $current = 2; }            // proposals stage
}

$errors = [];
$log    = ['date' => date('Y-m-d'), 'hours' => '', 'task' => ''];
// Save the freelancer's review of the client.
if ($p && $_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['review_project'])) {
    $review_error = tt_save_client_review((int) $_POST['review_project'], (int) ($_POST['rating'] ?? 0), $_POST['review'] ?? '');
    tt_flash($review_error ? 'Could not post your review: ' . $review_error : 'Thank you. Your review of the client was posted.');
    header('Location: ' . $base_url . 'freelancer/project-details.php?id=' . (int) $id);
    exit;
}

// Validate and record work logs for database-backed projects.
if ($p && $_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['log_hours'])) {
    $log['date']  = isset($_POST['date']) ? $_POST['date'] : '';
    $log['hours'] = isset($_POST['hours']) ? $_POST['hours'] : '';
    $log['task']  = trim(isset($_POST['task']) ? $_POST['task'] : '');
    $d = DateTime::createFromFormat('Y-m-d', $log['date']);
    if (!$d || $d->format('Y-m-d') !== $log['date'])                          { $errors[] = 'Choose the date you worked.'; }
    if ($log['hours'] === '' || (float) $log['hours'] < 0.5 || (float) $log['hours'] > 12) { $errors[] = 'Enter between 0.5 and 12 hours.'; }
    if (mb_strlen($log['task']) < 5)                                          { $errors[] = 'Describe the task (at least 5 characters).'; }
    if (!$errors && $id < 1000) {
        $errors[] = 'Work logs are available for active projects in your account.';
    }
    if (!$errors) {
        $err = tt_db_log_hours($id, $log['date'], (float) $log['hours'], $log['task']);
        if ($err) { $errors[] = $err; }
        else {
            tt_flash('Hours logged. The client will review them.');
            header('Location: ' . $base_url . 'freelancer/project-details.php?id=' . $id);
            exit;
        }
    }
}

// Upload and submit deliverables, preserving validation errors for the form.
if ($p && $_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['submit_work'])) {
    $up = tt_handle_uploads('deliverables');
    $message = trim((string) ($_POST['message'] ?? ''));
    if ($up['errors']) {
        tt_flash('Could not submit: ' . implode(' ', $up['errors']));
    } elseif ($id >= 1000) {
        if (!$up['files'] && mb_strlen($message) < 20) {
            tt_flash('Add at least one file or write a delivery message of at least 20 characters.');
        } else {
            $err = tt_db_submit_work($id, $message);
            if (!$err && $up['files']) { tt_save_attachments('deliverable', $id, $up['files']); }
            tt_flash($err ? 'Could not submit: ' . $err : 'Your work was submitted to the client.');
        }
    } elseif (!$up['files']) {
        tt_flash('Add at least one file to submit your work.');
    } else {
        tt_save_attachments('deliverable', $id, $up['files']);
        tt_flash('Your work was submitted to the client.');
    }
    header('Location: ' . $_SERVER['REQUEST_URI']);
    exit;
}

$page_title = $p ? $p['title'] : 'Project not found';
include '../includes/header.php';
include '../includes/client-nav.php';
?>

<?php if ($p && ($p['status'] ?? '') === 'removed'): ?>
<div class="notice-bar" role="status" style="margin-bottom:1rem;"><?= icon('info', 15) ?> This project was removed by an administrator. It is kept for your records, and no new actions can be taken on it.</div>
<?php endif; ?>
<nav class="crumbs" aria-label="Breadcrumb">
  <a href="my-projects.php">My Projects</a><span>/</span><span aria-current="page">Project Details</span>
</nav>

<?php if (!$p): ?>
  <div class="not-found"><div class="empty-art"><?= icon('alert', 40) ?></div><h1>Project not found</h1><p>This project is not available.</p><a href="my-projects.php" class="btn btn--dark">Back to My Projects</a></div>
<?php else:
  $is_hourly = $p['type'] === 'hourly';
  $days_left = max(0, (int) ceil((strtotime($p['deadline']) - strtotime(date('Y-m-d'))) / 86400));
  $status_label = ['ongoing' => 'Ongoing', 'overdue' => 'Overdue', 'completed' => 'Completed', 'offer' => 'Project Offer', 'waiting' => 'Waiting for contract', 'cancelled' => 'Cancelled', 'removed' => 'Removed'][$p['status']] ?? 'Waiting for contract';
?>

<div class="head-row">
  <div>
    <div style="display:flex; align-items:center; gap:0.6rem; flex-wrap:wrap;">
      <h1><?= e($p['title']) ?></h1>
      <span class="status status--<?= $p['status'] === 'completed' ? 'completed' : ($p['status'] === 'overdue' ? 'overdue' : 'ongoing') ?>"><?= e($status_label) ?></span>
      <span class="pill pill--blue"><?= $is_hourly ? 'Hourly' : 'Fixed Price' ?></span>
    </div>
    <div class="head-meta">
      <span>Client <strong><?= e($p['client']) ?></strong></span>
      <?php if ($is_hourly): ?><span>Hourly rate <strong>₱<?= number_format($p['rate']) ?>/hr</strong></span><span>Maximum hours <strong><?= (int) $p['max_hours'] ?> h</strong></span><?php endif; ?>
      <span>Start date <strong><?= e(date('M d, Y', strtotime($p['start']))) ?></strong></span>
      <span>End date <strong><?= e(date('M d, Y', strtotime($p['deadline']))) ?></strong></span>
    </div>
  </div>
  <div class="head-actions">
    <a href="messages.php" class="btn btn--row-outline"><?= icon('message', 13) ?> Message Client</a>
    <a href="report-dispute.php?tab=dispute" class="btn btn--danger-outline"><?= icon('flag', 13) ?> File a Dispute</a>
  </div>
</div>

<section class="box" style="margin-top:1.25rem;">
  <div class="status-banner">Current Status: <strong><?= $p['status'] === 'completed' ? 'Completed' : ($p['status'] === 'overdue' ? 'Overdue' : 'Project Started') ?></strong>
    <span style="margin-left:auto; font-size:0.74rem;"><?= (int) $p['progress'] ?>% complete</span></div>
  <div class="tracking-steps-scroll" role="region" aria-label="Project progress steps" tabindex="0">
    <ol class="tracking-steps">
      <?php foreach ($steps as $i => $label): $n = $i + 1;
        $cls = $n < $current ? 'is-done' : ($n === $current ? 'is-current' : ''); ?>
        <li class="<?= $cls ?>"><span class="dot"><?= $n < $current ? icon('check', 12) : $n ?></span><small><?= e($label) ?></small></li>
      <?php endforeach; ?>
    </ol>
  </div>
  <?php if ($p['revision']): ?>
  <div class="revision-banner">
    <div>
      <strong><?= icon('refresh', 13) ?> Revision requested by client · <?= e($p['revision']['date']) ?></strong>
      <p>“<?= e($p['revision']['message']) ?>”</p>
    </div>
    <a href="#submit-work" class="btn btn--primary">Resubmit Revised Work</a>
  </div>
  <?php endif; ?>
</section>

<div class="two-col" style="margin-top:1rem;">
  <div class="stack">
    <?php if ($is_hourly): ?>
    <section class="box">
      <div class="box-head">
        <h2>Work Log</h2>
        <span class="status status--pending">Hourly project</span>
      </div>
      <?php if ($errors): ?><div class="form-alert" role="alert"><?= icon('alert', 15) ?><div><?php foreach ($errors as $err): ?><div><?= e($err) ?></div><?php endforeach; ?></div></div><?php endif; ?>

      <form method="post" action="project-details.php?id=<?= (int) $id ?>" style="margin-top:0.6rem;">
        <input type="hidden" name="log_hours" value="1">
        <div class="field-row" style="grid-template-columns: 1fr 100px 2.4fr auto; align-items:start;">
          <div class="field" style="margin-top:0;"><label for="log-date">Date</label><input class="input" type="date" id="log-date" name="date" value="<?= e($log['date']) ?>" required></div>
          <div class="field" style="margin-top:0;"><label for="log-hours">Hours</label><input class="input" type="number" id="log-hours" name="hours" min="0.5" max="12" step="0.5" value="<?= e($log['hours']) ?>" required></div>
          <div class="field" style="margin-top:0;"><label for="log-task">Task</label><input class="input" type="text" id="log-task" name="task" value="<?= e($log['task']) ?>" minlength="5" placeholder="What did you do?" required></div>
          <button type="submit" class="btn btn--primary" style="height:44px; margin-top:1.55rem;"><?= icon('plus', 14) ?> Log Hours</button>
        </div>
      </form>

      <div style="overflow-x:auto; margin-top:0.8rem;">
        <table class="data-table">
          <thead><tr><th>Date</th><th>Hours</th><th>Task</th><th>Status</th></tr></thead>
          <tbody>
            <?php foreach ($p['worklog'] as $w): ?>
              <tr>
                <td><?= e(date('M d, Y', strtotime($w['date']))) ?></td>
                <td><?= number_format($w['hours'], 1) ?></td>
                <td><?= e($w['task']) ?><?php if (!empty($w['note'])): ?><small style="display:block; color:var(--color-error-text);">Reason: <?= e($w['note']) ?></small><?php endif; ?></td>
                <td><span class="status status--<?= $w['status'] === 'approved' ? 'released' : ($w['status'] === 'pending' ? 'pending' : 'past') ?>"><?= e(ucfirst($w['status'])) ?></span></td>
              </tr>
            <?php endforeach; ?>
          </tbody>
        </table>
      </div>
      <div class="hours-foot">
        <span>Logged <strong><?= number_format($p['hours_logged'], 1) ?> / <?= (int) $p['max_hours'] ?> h</strong></span>
        <span>Approved <strong><?= number_format($p['hours_approved'], 1) ?> h</strong></span>
        <span>Estimated pay <strong>₱<?= number_format($p['hours_approved'] * $p['rate']) ?></strong></span>
      </div>
      <p class="note-line">Hours cannot go over the Maximum Hours and can only be logged between the Start Date and the End Date.</p>
    </section>
    <?php endif; ?>

    <section class="box" id="submit-work">
      <h2>Submit Completed Work</h2>
      <?php if ($p['status'] === 'completed'): ?>
        <p class="muted">Delivery status: <strong><?= e(ucfirst($p['submitted']['status'] ?? 'approved')) ?></strong> · Payment released: <strong>₱<?= number_format($p['released'] ?? 0) ?></strong></p>
      <?php else: ?>
        <form method="post" action="project-details.php?id=<?= (int) $id ?>" style="margin-top:0.6rem;" enctype="multipart/form-data">
          <div class="field" style="margin-top:0;">
            <label for="msg-client">Message to client</label>
            <textarea id="msg-client" name="message" class="input" rows="3" maxlength="2000" style="height:auto; padding:0.7rem; font-size:0.8rem;" placeholder="Explain what you delivered and what to check."><?= $p['submitted'] ? e($p['submitted']['message']) : '' ?></textarea>
          </div>
          <label class="dropzone" style="margin-top:0.8rem;">
            <?= icon('upload', 20) ?>
            <strong>Upload files or add links</strong>
            <small>PDF, JPG, PNG or DOCX up to 10 MB each</small>
            <input type="file" name="deliverables[]" multiple>
          </label>
          <?php foreach (($p['submitted']['files'] ?? []) as $f): ?>
            <div class="file-row" style="margin-top:0.6rem;"><?= icon('file', 15) ?><span><?= e($f['name']) ?></span><span class="file-row__size"><?= e($f['size']) ?></span></div>
          <?php endforeach; ?>
          <div class="form-actions--plain"><button type="submit" name="submit_work" value="1" class="btn btn--primary" <?= !empty($p['submitted']['status']) && $p['submitted']['status'] === 'pending' ? 'disabled' : '' ?>><?= icon('upload', 14) ?> Submit Completed Work</button></div>
        </form>
      <?php endif; ?>
    </section>

    <section class="box">
      <h2>Status History</h2>
      <div style="overflow-x:auto;">
        <table class="data-table">
          <thead><tr><th>Date</th><th>Status</th><th>Note</th></tr></thead>
          <tbody>
            <?php foreach ($p['history'] as $h): ?>
              <tr><td><?= e($h['date']) ?></td><td><?= e($h['status']) ?></td><td><?= e($h['note']) ?></td></tr>
            <?php endforeach; ?>
          </tbody>
        </table>
      </div>
    </section>
  </div>

  <aside class="stack">
    <section class="box">
      <h2>Project Dates</h2>
      <div class="kv"><span>Start Date</span><strong><?= e(date('M d, Y', strtotime($p['start']))) ?></strong></div>
      <div class="kv"><span>End Date</span><strong><?= e(date('M d, Y', strtotime($p['deadline']))) ?></strong></div>
      <div class="kv"><span>Days left</span><strong style="color:var(--color-vibrant-teal);"><?= $p['status'] === 'completed' ? 'Finished' : $days_left . ' days' ?></strong></div>
    </section>
    <section class="box">
      <h2>Contract</h2>
      <div class="kv"><span>Status</span><span class="status status--<?= $p['contract_status'] === 'completed' ? 'released' : ($p['contract_status'] === 'pending' ? 'pending' : 'ongoing') ?>"><?= e($p['contract_status'] === 'completed' ? 'Completed' : ($p['contract_status'] === 'pending' ? 'Awaiting acceptance' : 'Active')) ?></span></div>
      <div class="kv"><span>Agreed on</span><strong><?= e(date('M d, Y', strtotime($p['start']))) ?></strong></div>
      <a href="#contract-details" class="btn btn--row-outline" style="width:100%; margin-top:0.7rem;">View Contract →</a>
    </section>
    <?php if ($is_hourly): ?>
    <section class="box">
      <h2>Hourly Billing</h2>
      <p class="muted">On the End Date, approved hours × your hourly rate, minus the <?= (int) $fee_percent ?>% platform fee, goes to your Earnings balance.</p>
    </section>
    <?php endif; ?>
    <?php if ($p['status'] === 'completed'): ?>
    <section class="box">
      <h2>Work Approved</h2>
      <p class="muted">The project is completed and the payment was released (minus the service fee).</p>
      <?php if ($p['status'] === 'completed' && !tt_review_done($id, tt_current_user()['id'])): ?>
      <a href="#review-client" class="btn btn--review" style="width:100%; margin-top:0.7rem;"><?= icon('star', 13) ?> Review Client</a>
      <?php endif; ?>
    </section>
    <?php endif; ?>
    <section class="warn-box">
      <h3>Having a problem?</h3>
      <p>You can file a dispute on any ongoing project.</p>
      <a href="report-dispute.php?tab=dispute" class="btn btn--danger-outline" style="width:100%; margin-top:0.6rem;"><?= icon('flag', 13) ?> File a Dispute</a>
    </section>
  </aside>
</div>

<section class="box" id="contract-details" style="margin-top:1rem;">
  <h2>Contract Details</h2>
  <div class="kv"><span>Project</span><strong><?= e($p['title']) ?></strong></div>
  <div class="kv"><span>Client</span><strong><?= e($p['client']) ?><?= $p['client_company'] !== '' ? ' · ' . e($p['client_company']) : '' ?></strong></div>
  <div class="kv"><span>Billing type</span><strong><?= $is_hourly ? 'Hourly' : 'Fixed Price' ?></strong></div>
  <?php if ($is_hourly): ?>
    <div class="kv"><span>Hourly rate</span><strong>₱<?= number_format($p['rate']) ?>/hr</strong></div>
    <div class="kv"><span>Maximum hours</span><strong><?= (int) $p['max_hours'] ?> h</strong></div>
  <?php endif; ?>
  <div class="kv"><span>Agreed amount</span><strong>₱<?= number_format($p['budget']) ?></strong></div>
  <div class="kv"><span>Start date</span><strong><?= e(date('M d, Y', strtotime($p['start']))) ?></strong></div>
  <div class="kv"><span>End date</span><strong><?= e(date('M d, Y', strtotime($p['deadline']))) ?></strong></div>
  <p class="note-line">The platform service fee is <?= (int) $fee_percent ?>%. Payments are simulated and no real money is moved.</p>
</section>


<?php endif; ?>

<?php if ($p && $p['status'] === 'completed' && !tt_review_done($id, tt_current_user()['id'])): ?>
<div class="modal-overlay" id="review-client" role="dialog" aria-modal="true" aria-labelledby="rc2-title">
  <div class="modal">
    <div class="modal__head"><h2 id="rc2-title">Review Client</h2><a href="#" class="modal__close" aria-label="Close"><?= icon('x', 18) ?></a></div>
    <div class="modal__who"><?= avatar('#FFEDD5', '#1E293B', 'bun', 36) ?><div><strong><?= e($p['client']) ?></strong><small><?= e($p['client_company']) ?> · <?= e($p['title']) ?></small></div></div>
    <form method="post" action="project-details.php?id=<?= (int) $id ?>">
        <input type="hidden" name="review_project" value="<?= (int) $id ?>">
      <p style="margin-top:1rem; font-size:0.78rem; font-weight:600;">Rating</p>
      <div class="star-pick">
        <?php for ($s = 5; $s >= 1; $s--): ?>
          <input type="radio" id="rc2-<?= $s ?>" name="rating" value="<?= $s ?>" <?= $s === 5 ? 'checked' : '' ?>>
          <label for="rc2-<?= $s ?>" aria-label="<?= $s ?> stars">★</label>
        <?php endfor; ?>
      </div>
      <div class="field"><label for="rc2-text" style="font-size:0.78rem; font-weight:600;">Review</label>
        <textarea id="rc2-text" name="review" class="input" rows="4" minlength="10" style="height:auto; padding:0.7rem; font-size:0.8rem;" placeholder="How did the client work with you?"></textarea></div>
      <p class="hint"><?= icon('info', 13) ?> Available once the client approves the work · once per project.</p>
      <div class="modal__foot"><a href="#" class="btn btn--outline">Cancel</a><button type="submit" class="btn btn--primary">Submit Review</button></div>
    </form>
  </div>
</div>
<?php endif; ?>
</main>

<?php include '../includes/footer.php'; ?>