<?php
/**
 * client/post-project.php - Post a new project, or edit one of your own projects (?id=N).
 * Validates project details, saves the project and its attachments, then returns to My Projects.
 */
// Set the page access role, navigation state, and shared database-backed helpers.
$user_role     = "client";
$base_url      = (rtrim(dirname(dirname($_SERVER['SCRIPT_NAME'])), '/') . '/');
$active_client = "post";

require_once __DIR__ . '/../includes/data.php';

// Load the active categories and skills used to populate and validate the form.
$categories = toptunity_category_catalog();
$skill_catalog = toptunity_skill_catalog();
$skill_names = array_keys($skill_catalog);

/* Edit mode: only projects this client posted (saved ones) can be edited. */
$edit_id = isset($_GET['id']) ? (int) $_GET['id'] : 0;
$saved   = tt_saved_projects_for_current_user();
$editing = ($edit_id && isset($saved[$edit_id])) ? $saved[$edit_id] : null;
if ($edit_id && !$editing) {
    tt_flash('That project can\'t be edited here.');
    header('Location: ' . $base_url . 'client/my-projects.php');
    exit;
}

// Populate an edit form from the selected project, or initialize an empty new-project form.
$form = $editing ? [
    'title'       => $editing['title'],
    'description' => $editing['intro'],
    'category'    => $editing['category'],
    'skills'      => $editing['skills'],
    'type'        => $editing['type'],
    'budget'      => $editing['type'] === 'fixed' ? $editing['budget'] : '',
    'rate'        => $editing['type'] === 'hourly' ? $editing['rate'] : '',
    'max_hours'   => $editing['type'] === 'hourly' ? $editing['max_hours'] : '',
    'deadline'    => $editing['deadline'],
    'files'       => $editing['files'],
] : [
    'title' => '', 'description' => '', 'category' => '', 'skills' => [], 'type' => 'fixed',
    'budget' => '', 'rate' => '', 'max_hours' => '', 'deadline' => '', 'files' => [],
];

/* Process submissions: normalize input values, then validate them on the server. */
$errors = [];
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    // Convert request data to the types and shapes expected by the validators and save functions.
    $in = [
        'title'       => trim(isset($_POST['title']) ? $_POST['title'] : ''),
        'description' => trim(isset($_POST['description']) ? $_POST['description'] : ''),
        'category'    => isset($_POST['category']) ? $_POST['category'] : '',
        'skills'      => array_values(array_unique(array_filter(array_map('trim', (array) (isset($_POST['skills']) ? $_POST['skills'] : [])), 'strlen'))),
        'type'        => (isset($_POST['billing_type']) && $_POST['billing_type'] === 'hourly') ? 'hourly' : 'fixed',
        'budget'      => (int) (isset($_POST['budget']) ? $_POST['budget'] : 0),
        'rate'        => (int) (isset($_POST['rate']) ? $_POST['rate'] : 0),
        'max_hours'   => (int) (isset($_POST['max_hours']) ? $_POST['max_hours'] : 0),
        'deadline'    => isset($_POST['deadline']) ? $_POST['deadline'] : '',
    ];

    // Validate required text, category, skill membership, and billing-specific limits.
    if (mb_strlen($in['title']) < 5)                       { $errors[] = 'Please enter a project title (at least 5 characters).'; }
    if (mb_strlen($in['title']) > 120)                     { $errors[] = 'The project title can be at most 120 characters.'; }
    if ($in['description'] === '')                         { $errors[] = 'Please describe the project.'; }
    if (mb_strlen($in['description']) > 3000)              { $errors[] = 'The description can be at most 3,000 characters.'; }
    if (!in_array($in['category'], $categories, true))     { $errors[] = 'Please choose a category.'; }
    if (!$in['skills'])                                    { $errors[] = 'Add at least one required skill.'; }
    $allowed_skills = array_fill_keys(array_map('strtolower', array_merge($skill_names, $editing ? $editing['skills'] : [])), true);
    foreach ($in['skills'] as $skill) {
        if (!isset($allowed_skills[strtolower($skill)])) {
            $errors[] = 'Choose required skills from the available skill list.';
            break;
        }
    }
    if ($in['type'] === 'fixed') {
        if ($in['budget'] < 500)                           { $errors[] = 'The budget must be at least ₱500.'; }
        if ($in['budget'] > 1000000)                       { $errors[] = 'The budget cannot be more than ₱1,000,000.'; }
    } else {
        if ($in['rate'] < 100)                             { $errors[] = 'The hourly rate must be at least ₱100.'; }
        if ($in['rate'] > 5000)                            { $errors[] = 'The hourly rate cannot be more than ₱5,000.'; }
        if ($in['max_hours'] < 1)                          { $errors[] = 'Enter the maximum hours.'; }
        if ($in['max_hours'] > 500)                        { $errors[] = 'The maximum hours cannot be more than 500.'; }
    }
    // Require a valid date and prevent a new project from starting with a past deadline.
    $d = DateTime::createFromFormat('Y-m-d', $in['deadline']);
    if (!$d || $d->format('Y-m-d') !== $in['deadline']) {
        $errors[] = 'Please choose a deadline.';
    } elseif (!$editing && $in['deadline'] < date('Y-m-d')) {
        $errors[] = 'The deadline must be today or later.';
    }

    $form = $in + ['files' => $editing ? $editing['files'] : []];
    $uploads = ['files' => [], 'errors' => []];
    // Upload attachments only after project fields pass validation.
    if (!$errors) {
        $uploads = tt_handle_uploads('attachments');
        $errors = array_merge($errors, $uploads['errors']);
        if ($errors) { tt_discard_uploads($uploads['files']); }
    }

    // Build the normalized record and save it as either an update or a new project.
    if (!$errors) {
        $record = [
            'title'     => $in['title'],
            'category'  => $in['category'],
            'type'      => $in['type'],
            'budget'    => $in['type'] === 'hourly' ? $in['rate'] * $in['max_hours'] : $in['budget'],
            'rate'      => $in['type'] === 'hourly' ? $in['rate'] : 0,
            'max_hours' => $in['type'] === 'hourly' ? $in['max_hours'] : 0,
            'deadline'  => $in['deadline'],
            'intro'     => $in['description'],
            'skills'    => $in['skills'],
            'files'     => array_merge($editing ? $editing['files'] : [], $uploads['files']),
        ];
        try {
            if ($editing) {
                if (!tt_update_saved_project($edit_id, $record)) {
                    throw new RuntimeException('This project is not yours to edit.');
                }
                tt_save_attachments('project', $edit_id, $uploads['files']);
                tt_flash('Your changes were saved.');
            } else {
                $new_id = tt_add_saved_project($record);
                tt_save_attachments('project', $new_id, $uploads['files']);
                tt_flash('Your project was posted. It now appears on your dashboard and in My Projects.');
            }
            header('Location: ' . $base_url . 'client/my-projects.php');
            exit;
        } catch (Throwable $e) {
            tt_discard_uploads($uploads['files']);
            // Show the real reason on the page instead of a blank "500" error
            $errors[] = 'The project could not be saved. Reason: ' . $e->getMessage();
        }
    }
}

// Derive display values used by the form and shared page layout.
$is_hourly = $form['type'] === 'hourly';
$max_desc  = 3000;

$page_title = $editing ? 'Edit Project' : 'Post a Project';
include '../includes/header.php';
include '../includes/client-nav.php';
?>

<div class="welcome-row">
  <div>
    <h1><?= $editing ? 'Edit Project' : 'Post a Project' ?></h1>
    <p class="subtle">Set your project requirements, billing type, budget and deadline.</p>
  </div>
</div>

<?php if ($errors): ?>
  <div class="form-alert" role="alert" style="margin-top:1.25rem;">
    <?= icon('alert', 15) ?>
    <div><?php foreach ($errors as $err): ?><div><?= e($err) ?></div><?php endforeach; ?></div>
  </div>
<?php endif; ?>

<div class="post-layout">

  <!-- Main form: project details, required skills, billing terms, deadline, and attachments. -->
  <form class="form-card" method="post" action="post-project.php<?= $editing ? '?id=' . (int) $edit_id : '' ?>" enctype="multipart/form-data">

    <div class="field">
      <label for="title">Project Title <span class="req">*</span></label>
      <input class="input" type="text" id="title" name="title" value="<?= e($form['title']) ?>" minlength="5" maxlength="120" placeholder="Enter a short project title" required>
    </div>

    <div class="field">
      <label for="description">Description <span class="req">*</span></label>
      <textarea id="description" name="description" maxlength="<?= $max_desc ?>" rows="5" placeholder="Describe the work, the goals and what you need delivered" required><?= e($form['description']) ?></textarea>
      <span class="char-count" id="desc-count"></span>
    </div>

    <div class="field-row">
      <div class="field">
        <label for="category">Category <span class="req">*</span></label>
        <select class="input" id="category" name="category" required>
          <option value="" disabled <?= $form['category'] === '' ? 'selected' : '' ?>>Choose a category</option>
          <?php foreach ($categories as $c): ?>
            <option value="<?= e($c) ?>" <?= $form['category'] === $c ? 'selected' : '' ?>><?= e($c) ?></option>
          <?php endforeach; ?>
        </select>
      </div>

      <div class="field">
        <label for="skill-input">Required Skills <span class="req">*</span></label>
        <div class="skill-box" id="skill-box">
          <?php foreach ($form['skills'] as $skill): ?>
            <span class="chip--removable"><?= e($skill) ?><input type="hidden" name="skills[]" value="<?= e($skill) ?>"><button type="button" class="chip-x" aria-label="Remove <?= e($skill) ?>"><?= icon('x', 11) ?></button></span>
          <?php endforeach; ?>
          <select class="skill-input" id="skill-input" aria-label="Choose a required skill">
            <option value="">Choose a skill…</option>
            <?php foreach ($skill_names as $skill): ?>
              <option value="<?= e($skill) ?>"><?= e($skill) ?></option>
            <?php endforeach; ?>
          </select>
        </div>
        <span class="hint"><?= icon('info', 13) ?> Choose skills from the list. They power the match percentage.</span>
      </div>
    </div>

    <!-- Billing selection controls which price fields are active and how the project is billed. -->
    <div class="field">
      <label>Billing Type</label>
      <div class="billing-wrap">
        <input type="radio" id="bt-fixed"  name="billing_type" value="fixed"  class="sr-only" <?= !$is_hourly ? 'checked' : '' ?>>
        <input type="radio" id="bt-hourly" name="billing_type" value="hourly" class="sr-only" <?= $is_hourly ? 'checked' : '' ?>>

        <div class="billing-cards">
          <label for="bt-fixed" class="billing-card billing-card--fixed">
            <span class="radio-dot"></span>
            <span>
              <strong>Fixed Price</strong>
              <small>One budget for the whole project. Paid when you approve the work.</small>
            </span>
          </label>
          <label for="bt-hourly" class="billing-card billing-card--hourly">
            <span class="radio-dot"></span>
            <span>
              <strong>Hourly</strong>
              <small>Pay for approved hours. Billed on the deadline (End Date).</small>
            </span>
          </label>
        </div>

        <div class="billing-fields">
          <div class="field f-fixed">
            <label for="budget">Budget (₱) <span class="req">*</span></label>
            <div class="input-prefix">
              <span>₱</span>
              <input class="input" type="number" id="budget" name="budget" min="1" step="1" value="<?= e($form['budget']) ?>" placeholder="0" <?= $is_hourly ? 'disabled' : 'required' ?>>
            </div>
          </div>

          <div class="f-hourly">
            <div class="field-row">
              <div class="field">
                <label for="hourly-rate">Hourly Rate (₱/hr) <span class="req">*</span></label>
                <div class="input-prefix">
                  <span>₱</span>
                  <input class="input" type="number" id="hourly-rate" name="rate" min="1" step="1" value="<?= e($form['rate']) ?>" placeholder="0" <?= $is_hourly ? 'required' : 'disabled' ?>>
                </div>
              </div>
              <div class="field">
                <label for="max-hours">Maximum Hours <span class="req">*</span></label>
                <input class="input" type="number" id="max-hours" name="max_hours" min="1" step="1" value="<?= e($form['max_hours']) ?>" placeholder="0" <?= $is_hourly ? 'required' : 'disabled' ?>>
              </div>
            </div>
            <p class="computed-total" id="hourly-total"></p>
          </div>
        </div>
      </div>
    </div>

    <div class="field">
      <label for="deadline">Deadline <span class="req">*</span></label>
      <input class="input" type="date" id="deadline" name="deadline" value="<?= e($form['deadline']) ?>" min="<?= e(date('Y-m-d')) ?>" required>
    </div>

    <!-- Optional reference files are uploaded with the project and remain visible while editing. -->
    <div class="field">
      <label>Attachments <span style="font-weight:500; color:var(--color-muted-gray);">(optional)</span></label>
      <label class="dropzone">
        <?= icon('upload', 22) ?>
        <strong>Drag files here or <a>browse</a></strong>
        <small>PDF, JPG, PNG, DOCX up to 10 MB</small>
        <input type="file" id="attachments" name="attachments[]" multiple accept=".pdf,.jpg,.jpeg,.png,.docx">
      </label>

      <div class="file-list" id="new-files"></div>
      <?php foreach ($form['files'] as $f): ?>
        <div class="file-row">
          <?= icon('file', 15) ?>
          <span><?= e($f['name']) ?></span>
          <span class="file-row__size"><?= e($f['size']) ?></span>
        </div>
      <?php endforeach; ?>
    </div>

    <div class="form-actions">
      <div class="form-actions__buttons">
        <button type="submit" class="btn btn--primary"><?= icon('send', 15) ?> <?= $editing ? 'Save Changes' : 'Post' ?></button>
        <a href="<?= e($base_url) ?>client/my-projects.php" class="btn btn--outline">Cancel</a>
      </div>
      <small>Your project appears in My Projects straight away.</small>
    </div>
  </form>

  <!-- Supporting guidance: posting tips, service-fee explanation, and simulated-payment notice. -->
  <aside class="side-stack">
    <div class="tip-card">
      <h2><?= icon('info', 16) ?> Tips</h2>
      <ul>
        <li>Use a clear title freelancers can search for.</li>
        <li>List every required skill. They power the match %.</li>
        <li>Attach samples or references if you have them.</li>
      </ul>
    </div>

    <div class="fee-mini">
      <h2>Service Fee</h2>
      <p>A <?= (int) tt_service_fee() ?>% platform service fee is deducted from the amount released to the freelancer. Fixed Price: on approval. Hourly: on the End Date.</p>
      <a href="<?= e($base_url) ?>pages/pricing.php" class="section-link">See Pricing <?= icon('arrow-right', 14) ?></a>
    </div>

    <div class="info-callout">
      <?= icon('info', 15) ?>
      <span><strong>Simulated payments.</strong> No real money is used. Payments only update the records in the database.</span>
    </div>
  </aside>

</div>

</main>

<?php include '../includes/footer.php'; ?>