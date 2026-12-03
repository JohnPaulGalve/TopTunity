<?php
/**
 * freelancer/my-proposals.php - Matches the My Proposals design.
 */
$user_role     = "freelancer";
$base_url      = (rtrim(dirname(dirname($_SERVER['SCRIPT_NAME'])), '/') . '/');
$active_client = "proposals";

require_once __DIR__ . '/../includes/data.php';

// Your real proposals first, then the demo proposals (demo accounts only)
// Record withdrawals for database proposals or session-only demo proposals.
if ($_SERVER['REQUEST_METHOD'] === 'POST' && ($_POST['action'] ?? '') === 'withdraw') {
    $wk = (string) ($_POST['key'] ?? '');
    if ($wk !== '' && $wk[0] === 'r') { tt_withdraw_real_proposal((int) substr($wk, 1)); }
    elseif ($wk !== '') { $_SESSION[tt_demo_session_key()]['proposal_withdrawn'][$wk] = true; }
    header('Location: ' . $base_url . 'freelancer/my-proposals.php');
    exit;
}
// Merge real and sample proposals, then calculate status counts and filtered rows.
$pw_sess = $_SESSION[tt_demo_session_key()]['proposal_withdrawn'] ?? [];
$sample_props = array_map(function ($sp) use ($pw_sess) {
    $sp['key'] = 'd' . $sp['id'];
    $sp['real'] = false;
    if (!empty($pw_sess[$sp['key']])) { $sp['status'] = 'withdrawn'; }
    return $sp;
}, toptunity_freelancer_proposals());
$all = array_merge(tt_freelancer_db_proposal_rows(), $sample_props);
$tabs = ['all' => 'All', 'pending' => 'Pending', 'selected' => 'Selected', 'not_selected' => 'Not Selected', 'withdrawn' => 'Withdrawn'];
$status = isset($_GET['status']) && isset($tabs[$_GET['status']]) ? $_GET['status'] : 'all';
$counts = ['all' => count($all)];
foreach ($all as $p) { $bucket = in_array($p['status'], ['offer', 'selected'], true) ? 'selected' : $p['status']; $counts[$bucket] = ($counts[$bucket] ?? 0) + 1; }
$rows = array_values(array_filter($all, function ($p) use ($status) { return $status === 'all' || (in_array($p['status'], ['offer', 'selected'], true) ? 'selected' : $p['status']) === $status; }));

$label = ['pending' => 'Pending', 'selected' => 'Selected', 'offer' => 'Offer sent', 'ongoing' => 'Ongoing', 'completed' => 'Completed', 'not_selected' => 'Not Selected', 'withdrawn' => 'Withdrawn', 'declined' => 'Declined', 'accepted' => 'Accepted'];
$cls   = ['pending' => 'pending', 'selected' => 'released', 'offer' => 'pending', 'ongoing' => 'ongoing', 'completed' => 'released', 'not_selected' => 'cancelled', 'withdrawn' => 'cancelled', 'declined' => 'cancelled', 'accepted' => 'ongoing'];

$page_title = "My Proposals";
include '../includes/header.php';
include '../includes/client-nav.php';
?>

<div class="welcome-row">
  <div>
    <h1>My Proposals</h1>
    <p class="subtle">Track your applications.</p>
  </div>
</div>

<div class="filter-row" style="margin-top:1.25rem;">
  <p class="section-tag" style="margin:0;">Filter by status</p>
  <nav class="filter-tabs" aria-label="Filter by status">
    <?php foreach ($tabs as $key => $t): ?>
      <a href="my-proposals.php<?= $key === 'all' ? '' : '?status=' . e($key) ?>" class="filter-tab <?= $status === $key ? 'is-active' : '' ?>">
        <?= e($t) ?> · <?= $key === 'all' ? (int) $counts['all'] : (isset($counts[$key]) ? (int) $counts[$key] : 0) ?>
      </a>
    <?php endforeach; ?>
  </nav>
</div>

<?php if (!$rows): ?>
  <div class="empty-state empty-state--design" style="margin-top:1.5rem;">
    <div class="empty-art"><?= icon('clipboard', 40) ?></div>
    <h3><?= $all ? 'No proposals in this group' : "You haven't sent any proposals yet" ?></h3>
    <p>Find a project that matches your skills and send your first proposal.</p>
    <a href="find-projects.php" class="btn btn--dark">Find Projects</a>
  </div>
<?php else: ?>
  <div class="project-list" style="margin-top:1.25rem;">
    <?php foreach ($rows as $p): $selected = in_array($p['status'], ['selected', 'offer', 'ongoing', 'completed'], true); ?>
      <article class="project-row" style="grid-template-columns: auto 1fr auto; <?= $selected ? 'border-color:#99F6E4; background:#F4FBFA;' : '' ?>">
        <div style="flex-shrink:0;"><?php $client_avatar = !empty($p['client_id']) ? tt_user_avatar_asset((int) $p['client_id']) : null; ?><?= $client_avatar ? tt_avatar_image_html($client_avatar, 44, $base_url, $p['client'] ?? 'Client') : avatar('#E0F2F1', '#1E293B', 'short', 44) ?></div>
        <div>
          <div class="project-row__title">
            <h3><?= e($p['title']) ?></h3>
            <span class="status status--<?= e($cls[$p['status']]) ?>"><?= e($label[$p['status']]) ?></span>
            <span class="pill pill--blue"><?= $p['type'] === 'hourly' ? 'Hourly' : 'Fixed Price' ?></span>
          </div>
          <div class="project-row__meta">
            <span>Client <strong><?= e($p['client']) ?></strong></span>
            <span>Offer <strong>₱<?= number_format($p['offer']) ?><?= $p['type'] === 'hourly' ? '/hr' : '' ?></strong></span>
            <span>Estimated <strong><?= (int) $p['days'] ?> days</strong></span>
          </div>
          <div class="project-row__meta" style="margin-top:0.35rem;"><span>Submitted <strong><?= e(date('M d, Y', strtotime($p['sent']))) ?></strong></span></div>
        </div>
        <div class="project-row__actions">
          <?php if ($p['status'] === 'offer'): ?>
            <a href="my-projects.php#offer" class="btn btn--primary"><?= icon('arrow-right', 13) ?> Go to Project Offer</a>
          <?php elseif (in_array($p['status'], ['ongoing', 'completed'], true)): ?>
            <a href="project-details.php?id=<?= (int) $p['project_id'] ?>" class="btn btn--row-outline"><?= icon('refresh', 13) ?> View Project</a>
          <?php elseif ($p['status'] === 'accepted'): ?>
            <a href="my-projects.php" class="btn btn--row-outline"><?= icon('refresh', 13) ?> View Project</a>
          <?php elseif ($p['status'] === 'pending'): ?>
            <a href="messages.php<?= !empty($p['client_id']) ? '?with=' . (int) $p['client_id'] : '' ?>" class="btn btn--row-outline"><?= icon('message', 13) ?> Message Client</a>
            <form method="post" action="my-proposals.php" style="display:inline;"><input type="hidden" name="action" value="withdraw"><input type="hidden" name="key" value="<?= e($p['key']) ?>"><button type="submit" class="btn btn--danger-outline">Withdraw Proposal</button></form>
          <?php endif; ?>
          <a href="<?= e($base_url) ?>freelancer/submit-proposal.php?id=<?= (int) $p['project_id'] ?>" class="btn--row-dark">View Proposal</a>
        </div>
      </article>
    <?php endforeach; ?>
  </div>
<?php endif; ?>

<div class="note-box" style="margin-top:1.25rem;">
  <?= icon('info', 14) ?> When a client selects another freelancer, your proposal is automatically marked as Not Selected. You can withdraw a proposal only before the client decides.
</div>

</main>

<?php include '../includes/footer.php'; ?>