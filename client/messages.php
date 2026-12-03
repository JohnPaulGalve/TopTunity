<?php
/**
 * client/messages.php - Conversations with freelancers.
 * Open a thread with ?c=N (0-based index). Sending is not connected to a database yet.
 */
$user_role     = "client";
$base_url      = (rtrim(dirname(dirname($_SERVER['SCRIPT_NAME'])), '/') . '/');
$active_client = "";

require_once __DIR__ . '/../includes/data.php';

$me      = toptunity_current_client();
$threads = toptunity_client_threads();

$q      = isset($_GET['q']) ? trim($_GET['q']) : '';
$open   = isset($_GET['c']) ? (int) $_GET['c'] : 0;
// Resolve the open conversation from either its list position or the other participant's ID.
if (!isset($threads[$open])) { $open = 0; }
if (isset($_GET['with'])) {
    foreach ($threads as $ti => $tt) { if (!empty($tt['real']) && (int) $tt['with'] === (int) $_GET['with']) { $open = $ti; } }
}
// Save real messages in the database and keep demo replies in the current session.
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['message'])) {
    $t = $threads[$open] ?? null;
    if ($t && !empty($t['real'])) {
        $err = tt_send_message($t['with'], $_POST['message']);
        if ($err) { tt_flash('Could not send: ' . $err); }
        header('Location: ' . $base_url . 'client/messages.php?with=' . (int) $t['with']);
    } else {
        $dk = 'demo_' . (int) (tt_current_user()['id'] ?? 0);
        $key = ($threads[$open]['name'] ?? '') . '|' . ($threads[$open]['project_id'] ?? 0);
        $body = trim($_POST['message']);
        if ($body !== '' && mb_strlen($body) <= 2000) {
            $_SESSION[$dk][$key][] = ['from' => 'me', 'text' => $body, 'time' => 'Just now'];
        }
        header('Location: ' . $_SERVER['REQUEST_URI']);
    }
    exit;
}
// Mark the active thread as read and merge any session-only demo replies.
if (!empty($threads[$open]['real'])) { tt_mark_thread_read($threads[$open]['with']); }
elseif (!empty($threads[$open])) { tt_mark_demo_thread_read($threads[$open]); $threads = toptunity_client_threads(); }

$thread = $threads ? $threads[$open] : null;
if ($thread && empty($thread['real'])) {
    $dk = 'demo_' . (int) (tt_current_user()['id'] ?? 0);
    $key = $thread['name'] . '|' . ($thread['project_id'] ?? 0);
    if (!empty($_SESSION[$dk][$key])) { $thread['messages'] = array_merge($thread['messages'], $_SESSION[$dk][$key]); }
}

// Filter the conversation list by the entered name or project text.
$shown = [];
foreach ($threads as $i => $t) {
    if ($q === '' || stripos($t['name'] . ' ' . $t['project'], $q) !== false) { $shown[$i] = $t; }
}

// Build a thread URL while retaining the current search term.
function msg_url($i, $q)
{
    $p = ['c' => $i];
    if ($q !== '') { $p['q'] = $q; }
    return 'messages.php?' . http_build_query($p);
}

$page_title = "Messages";
include '../includes/header.php';
include '../includes/client-nav.php';
?>

<div class="welcome-row">
  <div>
    <h1>Messages</h1>
    <p class="subtle">Talk with your freelancers about projects, proposals and contracts.</p>
  </div>
</div>

<div class="msg-layout">

  <!-- Conversation list -->
  <aside class="convo-pane">
    <form class="convo-search" method="get" action="messages.php" role="search">
      <div class="search-compact" style="width:100%;">
        <?= icon('search', 15) ?>
        <input type="search" name="q" value="<?= e($q) ?>" placeholder="Search conversations…" aria-label="Search conversations">
      </div>
    </form>

    <div class="convo-list">
      <?php if (!$shown): ?>
        <p class="muted" style="padding:1rem;">No conversations yet.</p>
      <?php endif; ?>
      <?php foreach ($shown as $i => $t): ?>
        <a href="<?= e(msg_url($i, $q)) ?>" class="convo-item <?= $i === $open ? 'is-active' : '' ?>" style="display:flex; text-decoration:none;">
          <?= avatar($t['bg'], $t['hair'], $t['style'], 36) ?>
          <div class="convo-item__body">
            <div class="convo-item__top">
              <strong><?= e($t['name']) ?><?php if ($t['unread']): ?><span class="unread-dot"></span><?php endif; ?></strong>
              <time><?= e($t['time']) ?></time>
            </div>
            <small><?= e($t['project']) ?></small>
            <p><?= e($t['preview']) ?></p>
          </div>
        </a>
      <?php endforeach; ?>
    </div>
  </aside>

  <!-- Chat -->
  <?php if (!$thread): ?>
  <section class="chat-pane" style="align-items:center; justify-content:center;">
    <div class="empty-state empty-state--design" style="border:0;">
      <div class="empty-art"><?= icon('message', 40) ?></div>
      <h3>No conversations yet</h3>
      <p>Messages with freelancers will appear here once you work with them.</p>
    </div>
  </section>
  <?php else: ?>
  <section class="chat-pane">
    <header class="chat-head">
      <div>
        <strong><?= e($thread['name']) ?></strong>
        <small>Conversation · <a href="project-tracking.php?id=<?= (int) $thread['project_id'] ?>"><?= e($thread['project']) ?> · View Project</a></small>
      </div>
      <a href="report-dispute.php?tab=report&amp;user=<?= !empty($thread['real']) && !empty($thread['with']) ? (5000 + (int) $thread['with']) : 'sample-' . (int) $open ?>" class="btn btn--row-outline"><?= icon('flag', 13) ?> Report User</a>
    </header>

    <div class="chat-body">
      <div class="day-tag">Today</div>
      <?php foreach ($thread['messages'] as $m): ?>
        <?php if (!empty($m['file'])): ?>
          <div class="bubble-row bubble-row--<?= $m['from'] === 'me' ? 'me' : 'them' ?>">
            <div class="bubble-file"><?= icon('file', 18) ?><span><?= e($m['file']['name']) ?></span><small><?= e($m['file']['size']) ?></small></div>
            <div class="bubble" style="margin-top:0.4rem;"><?= e($m['text']) ?></div>
            <span class="bubble-time"><?= e($m['time']) ?></span>
          </div>
        <?php else: ?>
          <div class="bubble-row bubble-row--<?= $m['from'] === 'me' ? 'me' : 'them' ?>">
            <div class="bubble"><?= e($m['text']) ?></div>
            <span class="bubble-time"><?= e($m['time']) ?></span>
          </div>
        <?php endif; ?>
      <?php endforeach; ?>
    </div>

    <form class="composer" method="post" action="">
      <textarea name="message" maxlength="2000" placeholder="Write a message…" rows="1" aria-label="Write a message"></textarea>
      <button type="submit" class="btn btn--primary"><?= icon('send', 14) ?> Send</button>
    </form>
    <p class="msg-foot"><?= icon('lock', 11) ?> Messages are saved securely. The administrator can only view them when they are part of a report or dispute.</p>
  </section>
  <?php endif; ?>

</div>

</main>

<?php include '../includes/footer.php'; ?>