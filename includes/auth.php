<?php
/**
 * includes/auth.php - sign in, sign up, sessions and access rules.
 * Account records are stored in MySQL; the active identity is kept in the PHP session.
 */
require_once __DIR__ . '/db.php';
require_once __DIR__ . '/helpers.php';

if (session_status() === PHP_SESSION_NONE) {
    session_start();
}

// Recheck client and freelancer account status so a suspended account cannot keep using an old session.
$session_user = $_SESSION['user'] ?? null;
if ($session_user && in_array($session_user['role'], ['client', 'freelancer'], true)) {
    $status_stmt = db()->prepare('SELECT status FROM users WHERE id = ? AND role = ?');
    $status_stmt->execute([(int) $session_user['id'], $session_user['role']]);
    $account_status = $status_stmt->fetchColumn();
    if ($account_status !== 'active') {
        unset($_SESSION['user']);
        $_SESSION['flash'] = $account_status === 'suspended'
            ? 'This account is suspended. Contact support for help.'
            : 'This account is deactivated. Contact support for help.';
        $base = rtrim(dirname(dirname((string) ($_SERVER['SCRIPT_NAME'] ?? '/'))), '/') . '/';
        header('Location: ' . $base . 'pages/login.php');
        exit;
    }
}

/* Form protection: every POST must carry this session's token. The token is added to every form automatically. */
function tt_csrf_token()
{
    if (empty($_SESSION['csrf'])) { $_SESSION['csrf'] = bin2hex(random_bytes(16)); }
    return $_SESSION['csrf'];
}

/** Reject browser POST requests that do not carry the current session's CSRF token. */
function tt_csrf_guard()
{
    if (PHP_SAPI === 'cli' || ($_SERVER['REQUEST_METHOD'] ?? '') !== 'POST') { return; }
    $sent = isset($_POST['csrf']) ? (string) $_POST['csrf'] : '';
    if (!hash_equals(tt_csrf_token(), $sent)) {
        http_response_code(403);
        echo 'Your form has expired. Go back, refresh the page, and try again.';
        exit;
    }
}

/** Add a hidden CSRF field to each rendered POST form. */
function tt_csrf_inject($html)
{
    $token = tt_csrf_token();
    return preg_replace('/(<form\b[^>]*\bmethod\s*=\s*["\']?post["\']?[^>]*>)/i',
                        '$1<input type="hidden" name="csrf" value="' . $token . '">', (string) $html);
}

if (PHP_SAPI !== 'cli') {
    tt_csrf_guard();
    ob_start('tt_csrf_inject');
}

/* Local testing only. Set to false before the site goes live, so reset links are never shown on screen. */
if (!defined('TT_LOCAL_SHOW_RESET_LINK')) { define('TT_LOCAL_SHOW_RESET_LINK', true); }

/* Sends a plain-text email. If the server cannot send it, the message is kept in storage/outbox so it is not lost. */
function tt_send_mail($to, $subject, $body)
{
    $headers = "From: support@toptunity.ph\r\nContent-Type: text/plain; charset=UTF-8";
    if (@mail($to, $subject, $body, $headers)) { return true; }
    $dir = __DIR__ . '/../storage/outbox';
    if (!is_dir($dir)) { @mkdir($dir, 0775, true); }
    $file = $dir . '/' . date('Ymd-His') . '-' . preg_replace('/[^a-z0-9]+/i', '_', strtolower($to)) . '.txt';
    file_put_contents($file, "To: $to\nSubject: $subject\n\n$body\n");
    error_log('TopTunity email not sent by the server; saved to ' . $file);
    return false;
}

/* Sign-in limit: after 5 failed attempts for an email within 15 minutes, further attempts are paused. */
function tt_sign_in_blocked($email)
{
    $stmt = db()->prepare("SELECT COUNT(*) FROM audit_logs WHERE action = 'failed sign-in' AND target = ? AND created_at > (NOW() - INTERVAL 15 MINUTE)");
    $stmt->execute([substr(strtolower(trim((string) $email)), 0, 120)]);
    return (int) $stmt->fetchColumn() >= 5;
}

/* Fallbacks so the site works even when PHP's mbstring extension is not installed. */
if (!function_exists('mb_strlen')) {
    /** Count Unicode characters when mbstring is unavailable. */
    function mb_strlen($str, $encoding = null)
    {
        return preg_match_all('/./su', (string) $str, $m) ?: strlen((string) $str);
    }
}
if (!function_exists('mb_substr')) {
    /** Slice Unicode characters when mbstring is unavailable. */
    function mb_substr($str, $start, $length = null, $encoding = null)
    {
        preg_match_all('/./su', (string) $str, $m);
        return implode('', array_slice($m[0], $start, $length));
    }
}







/** Start a signed-in session for this user. */
function tt_login($user)
{
    session_regenerate_id(true);
    $_SESSION['user'] = ['id' => $user['id'], 'name' => $user['name'], 'email' => $user['email'], 'role' => $user['role']];
}

/** Record sign-out, clear session data and invalidate the session cookie. */
function tt_logout()
{
    if (tt_current_user()) { tt_audit('sign out'); }
    tt_reset_demo_data();
    $_SESSION = [];
    if (ini_get('session.use_cookies')) {
        setcookie(session_name(), '', time() - 42000, '/');
    }
    session_destroy();
}

/** Return the identity stored in this session, or null for a visitor. */
function tt_current_user()
{
    return isset($_SESSION['user']) ? $_SESSION['user'] : null;
}

/** Set a one-time message (when $msg is given) or read and clear it. */
function tt_flash($msg = null)
{
    if ($msg !== null) {
        $_SESSION['flash'] = $msg;
        return null;
    }
    $m = isset($_SESSION['flash']) ? $_SESSION['flash'] : null;
    unset($_SESSION['flash']);
    return $m;
}

/** Where each role's home page is. */
function tt_home_for($role)
{
    if ($role === 'client')     { return 'client/dashboard.php'; }
    if ($role === 'freelancer') { return 'freelancer/dashboard.php'; }
    if ($role === 'admin')      { return 'admin/dashboard.php'; }
    return 'pages/index.php';
}

/**
 * Only allow a path relative to the site (no other websites).
 * Paths without a folder go to pages/, e.g. "freelancer-profile.php?id=2" -> "pages/freelancer-profile.php?id=2".
 */
function tt_clean_next($value)
{
    $value = trim((string) $value);
    if ($value === '' || preg_match('#^(https?:)?//#i', $value) || strpos($value, '\\') !== false || strpos($value, "\n") !== false) {
        return '';
    }
    if (!preg_match('#^(client|freelancer|admin|pages)/#', $value)) {
        $value = 'pages/' . $value;
    }
    return $value;
}

/** Send a signed-in user to the right place. */
function tt_redirect_after_login($user, $next, $base)
{
    if ($next !== '') {
        header('Location: ' . $base . $next);
        exit;
    }
    if (in_array($user['role'], ['client', 'freelancer', 'admin'], true)) {
        header('Location: ' . $base . tt_home_for($user['role']));
        exit;
    }
    tt_flash('Signed in as ' . $user['name'] . '. The ' . $user['role'] . ' area is coming next.');
    header('Location: ' . $base . 'pages/index.php');
    exit;
}

/** If someone is already signed in, send them to their home page instead of showing the form. */
function tt_redirect_if_signed_in($base, $next)
{
    $user = tt_current_user();
    if (!$user) {
        return;
    }
    // Only use the requested page if it belongs to this user's role (or is public), otherwise go home
    $allowed = $next !== '' && (strpos($next, $user['role'] . '/') === 0 || strpos($next, 'pages/') === 0);
    $target  = $allowed ? $next : tt_home_for($user['role']);
    header('Location: ' . $base . $target);
    exit;
}

/** The TopTunity logo always returns to the public homepage. */
function tt_brand_home()
{
    return 'pages/index.php';
}


/* ==========================================================================
   ACCOUNTS (stored in the MySQL "users" table; passwords are hashed)
   ========================================================================== */


/** Demo-account provisioning is disabled; real accounts are created through registration. */
function tt_ensure_demo_accounts()
{
    return;
}


/** One account by email, or null. */
function tt_find_user_by_email($email)
{
    tt_ensure_demo_accounts();
    $stmt = db()->prepare('SELECT id, name, email, role, password_hash AS password, status FROM users WHERE email = ? LIMIT 1');
    $stmt->execute([trim($email)]);
    $user = $stmt->fetch();
    return $user ?: null;
}

/** Creates a client or freelancer account. Returns the new user, or an error message. */
function tt_register_user($name, $email, $password, $role)
{
    try {
        $stmt = db()->prepare('INSERT INTO users (name, email, password_hash, role, avatar) VALUES (?, ?, ?, ?, ?)');
        $stmt->execute([$name, $email, password_hash($password, PASSWORD_DEFAULT), $role, tt_random_avatar_asset()]);
    } catch (PDOException $e) {
        if ((int) $e->getCode() === 23000) { return 'An account with this email already exists.'; }
        throw $e;
    }
    return ['id' => (int) db()->lastInsertId(), 'name' => $name, 'email' => $email, 'role' => $role];
}

/** Sends a time-limited password reset link when the account exists. */
function tt_request_password_reset($email, $base_url)
{
    $user = tt_find_user_by_email($email);
    if (!$user || $user['role'] === 'admin') { return; }

    // Replace stale reset records, then store only a hash of the newly generated token.
    $token = bin2hex(random_bytes(32));
    $hash = hash('sha256', $token);
    $pdo = db();
    $pdo->prepare('DELETE FROM password_reset_tokens WHERE user_id = ? OR expires_at < CURRENT_TIMESTAMP OR used_at IS NOT NULL')
        ->execute([(int) $user['id']]);
    $pdo->prepare('INSERT INTO password_reset_tokens (user_id, token_hash, expires_at) VALUES (?, ?, DATE_ADD(CURRENT_TIMESTAMP, INTERVAL 30 MINUTE))')
        ->execute([(int) $user['id'], $hash]);

    $host = isset($_SERVER['HTTP_HOST']) ? preg_replace('/[^A-Za-z0-9.:\-\[\]]/', '', $_SERVER['HTTP_HOST']) : 'localhost';
    $scheme = (!empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off') ? 'https' : 'http';
    $path = rtrim($base_url, '/') . '/pages/forgot-password.php?token=' . urlencode($token);
    $full_link = $scheme . '://' . $host . $path;
    $sent = tt_send_mail($user['email'], 'Reset your TopTunity password',
                         "Use this one-time link within 30 minutes to reset your password:\n\n" . $full_link);
    // Local testing only: show the link on this computer, because a mail call can report success without delivering anything
    if (defined('TT_LOCAL_SHOW_RESET_LINK') && TT_LOCAL_SHOW_RESET_LINK) { $_SESSION['local_reset_link'] = $full_link; }
}

/** True when a reset token exists and has not expired or been used. */
function tt_password_reset_token_valid($token)
{
    if (!preg_match('/^[a-f0-9]{64}$/', (string) $token)) { return false; }
    $stmt = db()->prepare('SELECT 1 FROM password_reset_tokens WHERE token_hash = ? AND used_at IS NULL AND expires_at > CURRENT_TIMESTAMP');
    $stmt->execute([hash('sha256', $token)]);
    return (bool) $stmt->fetchColumn();
}

/** Consumes a valid reset token and changes the account password. */
function tt_complete_password_reset($token, $password, $confirm)
{
    if (!preg_match('/^[a-f0-9]{64}$/', (string) $token)) { return 'This reset link is invalid or expired.'; }
    if (strlen($password) < 8 || !preg_match('/\d/', $password)) { return 'Your password must be at least 8 characters and include a number.'; }
    if ($password !== $confirm) { return 'The passwords do not match.'; }

    // Lock and consume the token in one transaction so it cannot be reused concurrently.
    $pdo = db();
    $pdo->beginTransaction();
    $stmt = $pdo->prepare('SELECT id, user_id FROM password_reset_tokens WHERE token_hash = ? AND used_at IS NULL AND expires_at > CURRENT_TIMESTAMP FOR UPDATE');
    $stmt->execute([hash('sha256', $token)]);
    $reset = $stmt->fetch();
    if (!$reset) {
        $pdo->rollBack();
        return 'This reset link is invalid or expired.';
    }
    $pdo->prepare('UPDATE users SET password_hash = ? WHERE id = ?')
        ->execute([password_hash($password, PASSWORD_DEFAULT), (int) $reset['user_id']]);
    $pdo->prepare('UPDATE password_reset_tokens SET used_at = CURRENT_TIMESTAMP WHERE id = ?')
        ->execute([(int) $reset['id']]);
    $pdo->commit();
    return null;
}


/* ==========================================================================
   DEMO RESET. Changes made by the demo accounts are not kept: they are
   cleared when a demo account signs in and when it signs out. The sample data
   in the code is never touched.
   ========================================================================== */

/** IDs reserved for demo client and freelancer accounts; none are currently provisioned. */
function tt_demo_ids()
{
    return [];
}


/** Demo data reset is a no-op while demo accounts are disabled. */
function tt_reset_demo_data()
{
    return;
}
/* ==========================================================================
   ACTIVITY / AUDIT LOG. Records who did what and when. A logging failure
   never stops the action itself.
   ========================================================================== */
/** Append an audit entry without allowing logging failures to interrupt the user's action. */
function tt_audit($action, $target = null, $user_id = null)
{
    try {
        $uid = $user_id ?? ((tt_current_user()['id'] ?? 0) ?? null);
        db()->prepare('INSERT INTO audit_logs (user_id, action, target) VALUES (?, ?, ?)')
            ->execute([$uid ? (int) $uid : null, mb_substr((string) $action, 0, 160),
                       $target === null ? null : mb_substr((string) $target, 0, 160)]);
    } catch (Throwable $e) {
        error_log('TopTunity audit log: ' . $e->getMessage());
    }
}