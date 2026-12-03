-- Demo data for visual presentation and workflow testing.
-- Run schema.sql, then migrations (project-service-fee.sql after contracts.sql and
-- project-removal.sql after work-logs.sql), then this file.
-- Safe to run repeatedly. Demo password for every seeded account: Demo12345
-- Cleanup: run database/demo-cleanup.sql; it removes demo rows but keeps shared categories and skills.

SET @demo_password_hash := '$2y$10$i9czN7gzkC4Aipq1ZfluK.1n8WjL6Bnu6BZIH8HAVJhHg.P4BCNkG';

-- Shared catalog data; retained after demo cleanup because other accounts may use it.
INSERT IGNORE INTO categories (name, work_group) VALUES
  ('Web Development', 'Programmer'),
  ('Mobile App Development', 'Programmer'),
  ('Graphic Design', 'Designer'),
  ('UI/UX Design', 'Designer'),
  ('Writing and Content', 'Writer'),
  ('Digital Marketing', 'Marketer'),
  ('Video and Animation', 'Editor'),
  ('Data Entry and Admin', 'Admin Assistant');

UPDATE categories SET work_group = 'Programmer' WHERE name IN ('Web Development', 'Mobile App Development');
UPDATE categories SET work_group = 'Designer' WHERE name IN ('Graphic Design', 'UI/UX Design');
UPDATE categories SET work_group = 'Writer' WHERE name = 'Writing and Content';
UPDATE categories SET work_group = 'Marketer' WHERE name = 'Digital Marketing';
UPDATE categories SET work_group = 'Editor' WHERE name = 'Video and Animation';
UPDATE categories SET work_group = 'Admin Assistant' WHERE name = 'Data Entry and Admin';

INSERT INTO skills (name, category_id)
SELECT x.name, c.id
FROM (
  SELECT 'PHP' AS name, 'Web Development' AS category UNION ALL
  SELECT 'MySQL', 'Web Development' UNION ALL
  SELECT 'JavaScript', 'Web Development' UNION ALL
  SELECT 'Laravel', 'Web Development' UNION ALL
  SELECT 'React', 'Web Development' UNION ALL
  SELECT 'HTML/CSS', 'Web Development' UNION ALL
  SELECT 'REST API', 'Web Development' UNION ALL
  SELECT 'Flutter', 'Mobile App Development' UNION ALL
  SELECT 'Firebase', 'Mobile App Development' UNION ALL
  SELECT 'Android Development', 'Mobile App Development' UNION ALL
  SELECT 'Logo Design', 'Graphic Design' UNION ALL
  SELECT 'Adobe Illustrator', 'Graphic Design' UNION ALL
  SELECT 'Photoshop', 'Graphic Design' UNION ALL
  SELECT 'Figma', 'UI/UX Design' UNION ALL
  SELECT 'UI Design', 'UI/UX Design' UNION ALL
  SELECT 'Prototyping', 'UI/UX Design' UNION ALL
  SELECT 'Copywriting', 'Writing and Content' UNION ALL
  SELECT 'Blog Writing', 'Writing and Content' UNION ALL
  SELECT 'Social Media Marketing', 'Digital Marketing' UNION ALL
  SELECT 'Google Ads', 'Digital Marketing' UNION ALL
  SELECT 'SEO', 'Digital Marketing' UNION ALL
  SELECT 'Premiere Pro', 'Video and Animation' UNION ALL
  SELECT 'After Effects', 'Video and Animation' UNION ALL
  SELECT 'Data Entry', 'Data Entry and Admin' UNION ALL
  SELECT 'Microsoft Excel', 'Data Entry and Admin' UNION ALL
  SELECT 'Virtual Assistance', 'Data Entry and Admin'
) x
JOIN categories c ON c.name = x.category
WHERE NOT EXISTS (SELECT 1 FROM skills s WHERE s.name = x.name);

-- Demo clients, freelancers, and an administrator. Existing demo accounts are reused by email.
INSERT IGNORE INTO users (name, email, password_hash, role, status) VALUES
  ('Andrea Reyes', 'andrea.reyes@demo.toptunity.local', @demo_password_hash, 'client', 'active'),
  ('Mark Santos', 'mark.santos@demo.toptunity.local', @demo_password_hash, 'client', 'active'),
  ('Liza Ramos', 'liza.ramos@demo.toptunity.local', @demo_password_hash, 'client', 'active'),
  ('Carlo Dizon', 'carlo.dizon@demo.toptunity.local', @demo_password_hash, 'client', 'active'),
  ('Grace Lim', 'grace.lim@demo.toptunity.local', @demo_password_hash, 'client', 'active'),
  ('Noel Garcia', 'noel.garcia@demo.toptunity.local', @demo_password_hash, 'client', 'active'),
  ('Mia Flores', 'mia.flores@demo.toptunity.local', @demo_password_hash, 'client', 'active'),
  ('Paolo Herrera', 'paolo.herrera@demo.toptunity.local', @demo_password_hash, 'client', 'active'),
  ('Rhea Villanueva', 'rhea.villanueva@demo.toptunity.local', @demo_password_hash, 'client', 'active'),
  ('Dante Cruz', 'dante.cruz@demo.toptunity.local', @demo_password_hash, 'client', 'active'),
  ('Miguel Cruz', 'miguel.cruz@demo.toptunity.local', @demo_password_hash, 'freelancer', 'active'),
  ('Bea Lim', 'bea.lim@demo.toptunity.local', @demo_password_hash, 'freelancer', 'active'),
  ('Jerome Castillo', 'jerome.castillo@demo.toptunity.local', @demo_password_hash, 'freelancer', 'active'),
  ('Janelle Aquino', 'janelle.aquino@demo.toptunity.local', @demo_password_hash, 'freelancer', 'active'),
  ('Ramon Villanueva', 'ramon.villanueva@demo.toptunity.local', @demo_password_hash, 'freelancer', 'active'),
  ('Noel Bautista', 'noel.bautista@demo.toptunity.local', @demo_password_hash, 'freelancer', 'active'),
  ('Ana Mendoza', 'ana.mendoza@demo.toptunity.local', @demo_password_hash, 'freelancer', 'active'),
  ('Paolo Garcia', 'paolo.garcia@demo.toptunity.local', @demo_password_hash, 'freelancer', 'active'),
  ('Rhea Santos', 'rhea.santos@demo.toptunity.local', @demo_password_hash, 'freelancer', 'active'),
  ('Kyla Torres', 'kyla.torres@demo.toptunity.local', @demo_password_hash, 'freelancer', 'active'),
  ('Demo Administrator', 'admin@demo.toptunity.local', @demo_password_hash, 'admin', 'active'),
  ('Samira Demo', 'samira.suspended@demo.toptunity.local', @demo_password_hash, 'freelancer', 'suspended'),
  ('Alex Demo', 'alex.deactivated@demo.toptunity.local', @demo_password_hash, 'client', 'deactivated');

INSERT INTO client_profiles (user_id, company, location, phone, about)
SELECT u.id, x.company, x.location, x.phone, x.about
FROM (
  SELECT 'andrea.reyes@demo.toptunity.local' AS email, 'Kape Lokal' AS company, 'Quezon City, Philippines' AS location, '+63 917 555 0101' AS phone, 'A neighborhood coffee shop growing its online ordering and loyalty experience.' AS about UNION ALL
  SELECT 'mark.santos@demo.toptunity.local', 'Santos Family Clinic', 'Makati City, Philippines', '+63 917 555 0102', 'A family clinic improving patient booking and follow-up.' UNION ALL
  SELECT 'liza.ramos@demo.toptunity.local', 'Ramos Bakehouse', 'Cebu City, Philippines', '+63 917 555 0103', 'A small bakery building a recognizable brand and better online presence.' UNION ALL
  SELECT 'carlo.dizon@demo.toptunity.local', 'Dizon Beach Resort', 'Batangas, Philippines', '+63 917 555 0104', 'A local resort attracting more guests through digital content.' UNION ALL
  SELECT 'grace.lim@demo.toptunity.local', 'Lim Logistics', 'Davao City, Philippines', '+63 917 555 0105', 'A growing delivery team digitizing customer and driver workflows.' UNION ALL
  SELECT 'noel.garcia@demo.toptunity.local', 'Northstar Learning Hub', 'Pasig City, Philippines', '+63 917 555 0106', 'A learning center creating useful resources for students and parents.' UNION ALL
  SELECT 'mia.flores@demo.toptunity.local', 'Flores Home Goods', 'Iloilo City, Philippines', '+63 917 555 0107', 'An independent home-goods shop preparing to expand online.' UNION ALL
  SELECT 'paolo.herrera@demo.toptunity.local', 'Herrera Property Group', 'Taguig City, Philippines', '+63 917 555 0108', 'A property team looking for practical tools and clear marketing.' UNION ALL
  SELECT 'rhea.villanueva@demo.toptunity.local', 'Green Basket Market', 'Bacolod City, Philippines', '+63 917 555 0109', 'A local grocery service improving operations and customer communications.' UNION ALL
  SELECT 'dante.cruz@demo.toptunity.local', 'Cruz Fitness Studio', 'Mandaluyong City, Philippines', '+63 917 555 0110', 'A fitness studio building a stronger community and online class experience.'
) x
JOIN users u ON u.email = x.email
ON DUPLICATE KEY UPDATE company = VALUES(company), location = VALUES(location), phone = VALUES(phone), about = VALUES(about);

INSERT INTO client_profiles (user_id, company, location, phone, about)
SELECT id, 'Demo Archive Client', 'Pasig City, Philippines', '+63 900 000 0301', 'A deactivated demo account for administrator account-status screens.'
FROM users WHERE email = 'alex.deactivated@demo.toptunity.local'
ON DUPLICATE KEY UPDATE company = VALUES(company), location = VALUES(location), phone = VALUES(phone), about = VALUES(about);

UPDATE users SET status_changed_at = DATE_SUB(NOW(), INTERVAL 14 DAY)
WHERE email IN ('samira.suspended@demo.toptunity.local', 'alex.deactivated@demo.toptunity.local');

INSERT INTO freelancer_profiles (user_id, title, location, hourly_rate, languages, about, available, phone)
SELECT u.id, x.title, x.location, x.rate, x.languages, x.about, x.available, x.phone
FROM (
  SELECT 'miguel.cruz@demo.toptunity.local' AS email, 'Full-Stack PHP Developer' AS title, 'Cebu City, Philippines' AS location, 450 AS rate, 'English, Cebuano' AS languages, 'I build dependable PHP and MySQL systems for small businesses, from ordering flows to inventory dashboards.' AS about, 1 AS available, '+63 917 555 0201' AS phone UNION ALL
  SELECT 'bea.lim@demo.toptunity.local', 'Brand and Graphic Designer', 'Quezon City, Philippines', 380, 'English, Filipino', 'I create thoughtful visual identities, packaging, and campaign artwork with production-ready files.', 1, '+63 917 555 0202' UNION ALL
  SELECT 'jerome.castillo@demo.toptunity.local', 'Backend and API Developer', 'Davao City, Philippines', 520, 'English, Filipino', 'I design documented REST APIs and database structures that are secure, maintainable, and easy to extend.', 1, '+63 917 555 0203' UNION ALL
  SELECT 'janelle.aquino@demo.toptunity.local', 'UI/UX and Web Designer', 'Bacolod City, Philippines', 420, 'English, Hiligaynon', 'I turn complex requirements into clear user flows, responsive interfaces, and testable prototypes.', 1, '+63 917 555 0204' UNION ALL
  SELECT 'ramon.villanueva@demo.toptunity.local', 'Flutter Mobile App Developer', 'Iloilo City, Philippines', 600, 'English, Ilonggo', 'I build Flutter apps with Firebase services, clear milestones, and practical release documentation.', 1, '+63 917 555 0205' UNION ALL
  SELECT 'noel.bautista@demo.toptunity.local', 'Video Editor and Motion Designer', 'Makati City, Philippines', 390, 'English, Filipino', 'I edit short-form social videos, event highlights, and product promos with captions and motion graphics.', 1, '+63 917 555 0206' UNION ALL
  SELECT 'ana.mendoza@demo.toptunity.local', 'Copywriter and Content Writer', 'Pasig City, Philippines', 320, 'English, Filipino', 'I write useful website copy, blog articles, and product descriptions in a friendly, consistent voice.', 1, '+63 917 555 0207' UNION ALL
  SELECT 'paolo.garcia@demo.toptunity.local', 'Digital Marketing Specialist', 'Taguig City, Philippines', 480, 'English, Filipino', 'I plan social campaigns and paid ads, then report results in plain language with practical next steps.', 1, '+63 917 555 0208' UNION ALL
  SELECT 'rhea.santos@demo.toptunity.local', 'Data and Virtual Admin Assistant', 'Cebu City, Philippines', 260, 'English, Cebuano', 'I organize records, spreadsheets, and recurring admin tasks with a careful eye for accuracy.', 1, '+63 917 555 0209' UNION ALL
  SELECT 'kyla.torres@demo.toptunity.local', 'Product Designer and Frontend Developer', 'Quezon City, Philippines', 560, 'English, Filipino', 'I combine Figma prototyping with React and accessible HTML/CSS to deliver polished product experiences.', 0, '+63 917 555 0210'
) x
JOIN users u ON u.email = x.email
ON DUPLICATE KEY UPDATE title = VALUES(title), location = VALUES(location), hourly_rate = VALUES(hourly_rate),
  languages = VALUES(languages), about = VALUES(about), available = VALUES(available), phone = VALUES(phone);

INSERT INTO freelancer_profiles (user_id, title, location, hourly_rate, languages, about, available, phone)
SELECT id, 'Demo Account on Hold', 'Pasig City, Philippines', 300, 'English, Filipino',
       'A suspended demo profile used to preview administrator account-status screens.', 0, '+63 900 000 0302'
FROM users WHERE email = 'samira.suspended@demo.toptunity.local'
ON DUPLICATE KEY UPDATE title = VALUES(title), location = VALUES(location), hourly_rate = VALUES(hourly_rate),
  languages = VALUES(languages), about = VALUES(about), available = VALUES(available), phone = VALUES(phone);

INSERT IGNORE INTO freelancer_skills (freelancer_id, skill_id)
SELECT u.id, s.id
FROM (
  SELECT 'miguel.cruz@demo.toptunity.local' AS email, 'PHP' AS skill UNION ALL SELECT 'miguel.cruz@demo.toptunity.local', 'MySQL' UNION ALL SELECT 'miguel.cruz@demo.toptunity.local', 'Laravel' UNION ALL SELECT 'miguel.cruz@demo.toptunity.local', 'JavaScript' UNION ALL
  SELECT 'bea.lim@demo.toptunity.local', 'Logo Design' UNION ALL SELECT 'bea.lim@demo.toptunity.local', 'Adobe Illustrator' UNION ALL SELECT 'bea.lim@demo.toptunity.local', 'Photoshop' UNION ALL
  SELECT 'jerome.castillo@demo.toptunity.local', 'REST API' UNION ALL SELECT 'jerome.castillo@demo.toptunity.local', 'PHP' UNION ALL SELECT 'jerome.castillo@demo.toptunity.local', 'MySQL' UNION ALL
  SELECT 'janelle.aquino@demo.toptunity.local', 'Figma' UNION ALL SELECT 'janelle.aquino@demo.toptunity.local', 'UI Design' UNION ALL SELECT 'janelle.aquino@demo.toptunity.local', 'Prototyping' UNION ALL SELECT 'janelle.aquino@demo.toptunity.local', 'HTML/CSS' UNION ALL
  SELECT 'ramon.villanueva@demo.toptunity.local', 'Flutter' UNION ALL SELECT 'ramon.villanueva@demo.toptunity.local', 'Firebase' UNION ALL SELECT 'ramon.villanueva@demo.toptunity.local', 'Android Development' UNION ALL
  SELECT 'noel.bautista@demo.toptunity.local', 'Premiere Pro' UNION ALL SELECT 'noel.bautista@demo.toptunity.local', 'After Effects' UNION ALL
  SELECT 'ana.mendoza@demo.toptunity.local', 'Copywriting' UNION ALL SELECT 'ana.mendoza@demo.toptunity.local', 'Blog Writing' UNION ALL SELECT 'ana.mendoza@demo.toptunity.local', 'SEO' UNION ALL
  SELECT 'paolo.garcia@demo.toptunity.local', 'Social Media Marketing' UNION ALL SELECT 'paolo.garcia@demo.toptunity.local', 'Google Ads' UNION ALL SELECT 'paolo.garcia@demo.toptunity.local', 'SEO' UNION ALL
  SELECT 'rhea.santos@demo.toptunity.local', 'Data Entry' UNION ALL SELECT 'rhea.santos@demo.toptunity.local', 'Microsoft Excel' UNION ALL SELECT 'rhea.santos@demo.toptunity.local', 'Virtual Assistance' UNION ALL
  SELECT 'kyla.torres@demo.toptunity.local', 'Figma' UNION ALL SELECT 'kyla.torres@demo.toptunity.local', 'React' UNION ALL SELECT 'kyla.torres@demo.toptunity.local', 'HTML/CSS' UNION ALL SELECT 'kyla.torres@demo.toptunity.local', 'Prototyping'
) x
JOIN users u ON u.email = x.email
JOIN skills s ON s.name = x.skill;

-- Sixteen projects cover all categories, both billing types, multiple statuses, and varied clients.
INSERT INTO projects
  (client_id, category_id, title, description, billing_type, budget, hourly_rate, max_hours, deadline,
   status, contract_status, freelancer_id, agreed_amount, start_date, contract_sent_at, created_at)
SELECT c.id, cat.id, x.title, x.description, x.billing_type, x.budget, x.hourly_rate, x.max_hours,
  DATE_ADD(CURDATE(), INTERVAL x.deadline_days DAY), x.project_status, x.contract_status, f.id,
  x.agreed_amount,
  CASE WHEN x.project_status IN ('ongoing', 'completed') THEN DATE_SUB(CURDATE(), INTERVAL x.age_days DAY) ELSE NULL END,
  CASE WHEN x.contract_status <> 'none' THEN DATE_SUB(NOW(), INTERVAL x.age_days DAY) ELSE NULL END,
  DATE_SUB(NOW(), INTERVAL x.age_days DAY)
FROM (
  SELECT 'Kape Lokal Ordering Website' AS title, 'Build a responsive menu and ordering site with pickup slots, order status, and a simple staff dashboard.' AS description, 'Web Development' AS category, 'andrea.reyes@demo.toptunity.local' AS client_email, 'fixed' AS billing_type, 48000 AS budget, 0 AS hourly_rate, 0 AS max_hours, 35 AS deadline_days, 'open' AS project_status, 'none' AS contract_status, NULL AS freelancer_email, 0 AS agreed_amount, 3 AS age_days UNION ALL
  SELECT 'Clinic Booking Website', 'Create a mobile-friendly clinic site with doctor profiles, appointment requests, and a staff scheduling view.', 'Web Development', 'mark.santos@demo.toptunity.local', 'fixed', 62000, 0, 0, 25, 'completed', 'completed', 'miguel.cruz@demo.toptunity.local', 59000, 55 UNION ALL
  SELECT 'Lim Logistics Tracking App', 'Create a customer and driver app for shipment updates, delivery proof, and status notifications.', 'Mobile App Development', 'grace.lim@demo.toptunity.local', 'fixed', 125000, 0, 0, 60, 'open', 'none', NULL, 0, 2 UNION ALL
  SELECT 'Resort Guest Companion App', 'Build a lightweight Flutter app for room requests, resort maps, and activity bookings.', 'Mobile App Development', 'carlo.dizon@demo.toptunity.local', 'fixed', 98000, 0, 0, 30, 'completed', 'completed', 'ramon.villanueva@demo.toptunity.local', 92000, 65 UNION ALL
  SELECT 'Ramos Bakehouse Brand Kit', 'Design a warm, memorable bakery identity with logo variations, packaging artwork, and a short usage guide.', 'Graphic Design', 'liza.ramos@demo.toptunity.local', 'fixed', 16000, 0, 0, 28, 'open', 'none', NULL, 0, 4 UNION ALL
  SELECT 'Flores Home Goods Product Set', 'Create a consistent set of product images and promotional graphics for a small online shop.', 'Graphic Design', 'mia.flores@demo.toptunity.local', 'fixed', 12000, 0, 0, 20, 'completed', 'completed', 'bea.lim@demo.toptunity.local', 11500, 48 UNION ALL
  SELECT 'Fitness Studio Member Experience', 'Map and prototype a simple member journey for class discovery, booking, and account management.', 'UI/UX Design', 'dante.cruz@demo.toptunity.local', 'hourly', 0, 480, 40, 35, 'open', 'none', NULL, 0, 1 UNION ALL
  SELECT 'Northstar Learning Portal Redesign', 'Improve the student dashboard, course navigation, and parent-facing progress screens.', 'UI/UX Design', 'noel.garcia@demo.toptunity.local', 'fixed', 36000, 0, 0, 18, 'completed', 'completed', 'janelle.aquino@demo.toptunity.local', 34000, 58 UNION ALL
  SELECT 'Green Basket Product Guides', 'Write clear product descriptions and two helpful articles for a local grocery delivery service.', 'Writing and Content', 'rhea.villanueva@demo.toptunity.local', 'fixed', 14000, 0, 0, 22, 'open', 'none', NULL, 0, 5 UNION ALL
  SELECT 'Herrera Property Area Guides', 'Write neighborhood guides and listing copy that sound accurate, welcoming, and easy to scan.', 'Writing and Content', 'paolo.herrera@demo.toptunity.local', 'fixed', 18000, 0, 0, 16, 'completed', 'completed', 'ana.mendoza@demo.toptunity.local', 17000, 72 UNION ALL
  SELECT 'Dizon Resort Social Campaign', 'Plan a month of social posts, short campaign copy, and a compact performance report.', 'Digital Marketing', 'carlo.dizon@demo.toptunity.local', 'hourly', 0, 420, 32, 30, 'open', 'none', NULL, 0, 2 UNION ALL
  SELECT 'Kape Lokal Launch Campaign', 'Prepare a local launch campaign with social content, audience testing, and clear weekly reporting.', 'Digital Marketing', 'andrea.reyes@demo.toptunity.local', 'fixed', 28000, 0, 0, 14, 'ongoing', 'active', 'paolo.garcia@demo.toptunity.local', 26000, 22 UNION ALL
  SELECT 'Cruz Studio Reels Package', 'Edit short workout reels with clean captions, consistent color, and a reusable title animation.', 'Video and Animation', 'dante.cruz@demo.toptunity.local', 'fixed', 22000, 0, 0, 25, 'open', 'none', NULL, 0, 3 UNION ALL
  SELECT 'Ramos Bakehouse Promo Video', 'Edit a short bakery profile video from supplied footage with captions and music.', 'Video and Animation', 'liza.ramos@demo.toptunity.local', 'fixed', 15000, 0, 0, 12, 'completed', 'completed', 'noel.bautista@demo.toptunity.local', 14500, 42 UNION ALL
  SELECT 'Green Basket Inventory Cleanup', 'Organize product and stock spreadsheets, remove duplicates, and prepare a clear weekly summary.', 'Data Entry and Admin', 'rhea.villanueva@demo.toptunity.local', 'hourly', 0, 240, 24, 21, 'open', 'none', NULL, 0, 1 UNION ALL
  SELECT 'Northstar Enrollment Records', 'Clean and reconcile enrollment records, document the process, and prepare a reusable Excel tracker.', 'Data Entry and Admin', 'noel.garcia@demo.toptunity.local', 'fixed', 11000, 0, 0, 10, 'completed', 'completed', 'rhea.santos@demo.toptunity.local', 10500, 80
) x
JOIN users c ON c.email = x.client_email
JOIN categories cat ON cat.name = x.category
LEFT JOIN users f ON f.email = x.freelancer_email
WHERE NOT EXISTS (SELECT 1 FROM projects p WHERE p.client_id = c.id AND p.title = x.title);

-- Additional projects make admin moderation, overdue work, contract offers, and removal visible.
INSERT INTO projects
  (client_id, category_id, title, description, billing_type, budget, hourly_rate, max_hours, deadline,
   status, contract_status, freelancer_id, agreed_amount, start_date, contract_sent_at,
   removed_from_status, removed_at, late_work_allowed, created_at)
SELECT c.id, cat.id, x.title, x.description, x.billing_type, x.budget, x.hourly_rate, x.max_hours,
       DATE_ADD(CURDATE(), INTERVAL x.deadline_days DAY), x.project_status, x.contract_status, f.id,
       x.agreed_amount,
       CASE WHEN x.contract_status IN ('active', 'completed') THEN DATE_SUB(CURDATE(), INTERVAL x.age_days DAY) ELSE NULL END,
       CASE WHEN x.contract_status IN ('pending', 'active', 'completed') THEN DATE_SUB(NOW(), INTERVAL x.age_days DAY) ELSE NULL END,
       x.removed_from_status,
       CASE WHEN x.project_status = 'removed' THEN DATE_SUB(NOW(), INTERVAL 3 DAY) ELSE NULL END,
       x.late_work_allowed,
       DATE_SUB(NOW(), INTERVAL x.age_days DAY)
FROM (
  SELECT 'Northstar Hourly Support' AS title, 'Provide weekly maintenance and small improvements to the learning portal.' AS description, 'Web Development' AS category, 'noel.garcia@demo.toptunity.local' AS client_email, 'hourly' AS billing_type, 0 AS budget, 520 AS hourly_rate, 20 AS max_hours, 25 AS deadline_days, 'ongoing' AS project_status, 'active' AS contract_status, 'jerome.castillo@demo.toptunity.local' AS freelancer_email, 10400 AS agreed_amount, NULL AS removed_from_status, 0 AS late_work_allowed, 8 AS age_days UNION ALL
  SELECT 'Ramos Brand Kit Contract Offer', 'Prepare the final logo package and print-ready bakery packaging files.', 'Graphic Design', 'liza.ramos@demo.toptunity.local', 'fixed', 16000, 0, 0, 30, 'open', 'pending', 'bea.lim@demo.toptunity.local', 14800, NULL, 0, 3 UNION ALL
  SELECT 'Green Basket Product Copy Selection', 'Write product descriptions for a seasonal grocery collection.', 'Writing and Content', 'rhea.villanueva@demo.toptunity.local', 'fixed', 14000, 0, 0, 20, 'open', 'pending', 'ana.mendoza@demo.toptunity.local', 13200, NULL, 0, 2 UNION ALL
  SELECT 'Cruz Fitness Campaign Support', 'Create and report on a month-long campaign for the studio launch.', 'Digital Marketing', 'dante.cruz@demo.toptunity.local', 'hourly', 0, 420, 30, -5, 'overdue', 'active', 'paolo.garcia@demo.toptunity.local', 12600, NULL, 1, 38 UNION ALL
  SELECT 'Dizon Cancelled Resort Guide', 'Draft a visitor guide for the resort, including local transport and activity details.', 'Writing and Content', 'carlo.dizon@demo.toptunity.local', 'fixed', 9000, 0, 0, 22, 'cancelled', 'none', NULL, 0, NULL, 0, 12 UNION ALL
  SELECT 'Ramos Removed Draft Listing', 'An archived demo listing retained to preview the administrator restore flow.', 'Graphic Design', 'liza.ramos@demo.toptunity.local', 'fixed', 8000, 0, 0, 28, 'removed', 'none', NULL, 0, 'open', 0, 18 UNION ALL
  SELECT 'Noel Closed Social Calendar', 'Plan a short social content calendar for the learning hub.', 'Digital Marketing', 'noel.garcia@demo.toptunity.local', 'fixed', 12000, 0, 0, 18, 'closed', 'none', NULL, 0, NULL, 0, 24 UNION ALL
  SELECT 'Lim Suspended Driver Portal', 'Build a dashboard for dispatch and driver assignments.', 'Web Development', 'grace.lim@demo.toptunity.local', 'fixed', 42000, 0, 0, 26, 'suspended', 'none', NULL, 0, NULL, 0, 16 UNION ALL
  SELECT 'Flores Past Deadline Catalog', 'Organize product categories and improve an existing catalog page.', 'Graphic Design', 'mia.flores@demo.toptunity.local', 'fixed', 11000, 0, 0, -10, 'open', 'none', NULL, 0, NULL, 0, 31 UNION ALL
  SELECT 'Lokal Campaign Reopened after Decline', 'Prepare a local campaign plan with a clear content calendar and simple reporting.', 'Digital Marketing', 'andrea.reyes@demo.toptunity.local', 'fixed', 18000, 0, 0, 26, 'open', 'none', NULL, 0, NULL, 0, 4
) x
JOIN users c ON c.email = x.client_email
JOIN categories cat ON cat.name = x.category
LEFT JOIN users f ON f.email = x.freelancer_email
WHERE NOT EXISTS (SELECT 1 FROM projects p WHERE p.client_id = c.id AND p.title = x.title);

-- Skills required by each seeded project.
INSERT IGNORE INTO project_skills (project_id, skill_id)
SELECT p.id, s.id
FROM (
  SELECT 'Kape Lokal Ordering Website' AS title, 'PHP' AS skill UNION ALL SELECT 'Kape Lokal Ordering Website', 'MySQL' UNION ALL SELECT 'Kape Lokal Ordering Website', 'JavaScript' UNION ALL
  SELECT 'Clinic Booking Website', 'Laravel' UNION ALL SELECT 'Clinic Booking Website', 'MySQL' UNION ALL
  SELECT 'Lim Logistics Tracking App', 'Flutter' UNION ALL SELECT 'Lim Logistics Tracking App', 'Firebase' UNION ALL
  SELECT 'Resort Guest Companion App', 'Flutter' UNION ALL SELECT 'Resort Guest Companion App', 'Android Development' UNION ALL SELECT 'Resort Guest Companion App', 'Firebase' UNION ALL
  SELECT 'Ramos Bakehouse Brand Kit', 'Logo Design' UNION ALL SELECT 'Ramos Bakehouse Brand Kit', 'Adobe Illustrator' UNION ALL
  SELECT 'Flores Home Goods Product Set', 'Photoshop' UNION ALL SELECT 'Flores Home Goods Product Set', 'Adobe Illustrator' UNION ALL
  SELECT 'Fitness Studio Member Experience', 'Figma' UNION ALL SELECT 'Fitness Studio Member Experience', 'Prototyping' UNION ALL
  SELECT 'Northstar Learning Portal Redesign', 'Figma' UNION ALL SELECT 'Northstar Learning Portal Redesign', 'UI Design' UNION ALL
  SELECT 'Green Basket Product Guides', 'Copywriting' UNION ALL SELECT 'Green Basket Product Guides', 'Blog Writing' UNION ALL
  SELECT 'Herrera Property Area Guides', 'Copywriting' UNION ALL SELECT 'Herrera Property Area Guides', 'SEO' UNION ALL
  SELECT 'Dizon Resort Social Campaign', 'Social Media Marketing' UNION ALL SELECT 'Dizon Resort Social Campaign', 'Google Ads' UNION ALL
  SELECT 'Kape Lokal Launch Campaign', 'Social Media Marketing' UNION ALL SELECT 'Kape Lokal Launch Campaign', 'Google Ads' UNION ALL
  SELECT 'Cruz Studio Reels Package', 'Premiere Pro' UNION ALL SELECT 'Cruz Studio Reels Package', 'After Effects' UNION ALL
  SELECT 'Ramos Bakehouse Promo Video', 'Premiere Pro' UNION ALL SELECT 'Ramos Bakehouse Promo Video', 'After Effects' UNION ALL
  SELECT 'Green Basket Inventory Cleanup', 'Data Entry' UNION ALL SELECT 'Green Basket Inventory Cleanup', 'Microsoft Excel' UNION ALL
  SELECT 'Northstar Enrollment Records', 'Microsoft Excel' UNION ALL SELECT 'Northstar Enrollment Records', 'Virtual Assistance'
) x
JOIN projects p ON p.title = x.title
JOIN skills s ON s.name = x.skill
JOIN users c ON c.id = p.client_id AND c.email LIKE '%@demo.toptunity.local';

INSERT IGNORE INTO project_skills (project_id, skill_id)
SELECT p.id, s.id
FROM (
  SELECT 'Northstar Hourly Support' AS title, 'PHP' AS skill UNION ALL SELECT 'Northstar Hourly Support', 'MySQL' UNION ALL
  SELECT 'Ramos Brand Kit Contract Offer', 'Logo Design' UNION ALL SELECT 'Ramos Brand Kit Contract Offer', 'Adobe Illustrator' UNION ALL
  SELECT 'Green Basket Product Copy Selection', 'Copywriting' UNION ALL SELECT 'Green Basket Product Copy Selection', 'SEO' UNION ALL
  SELECT 'Cruz Fitness Campaign Support', 'Social Media Marketing' UNION ALL SELECT 'Cruz Fitness Campaign Support', 'Google Ads' UNION ALL
  SELECT 'Flores Past Deadline Catalog', 'Photoshop' UNION ALL SELECT 'Flores Past Deadline Catalog', 'Adobe Illustrator' UNION ALL
  SELECT 'Lokal Campaign Reopened after Decline', 'Social Media Marketing' UNION ALL SELECT 'Lokal Campaign Reopened after Decline', 'Google Ads'
) x
JOIN projects p ON p.title = x.title
JOIN skills s ON s.name = x.skill
JOIN users c ON c.id = p.client_id AND c.email LIKE '%@demo.toptunity.local';

-- Varied proposals for open and contracted projects. Unique project/freelancer pairs make reruns safe.
INSERT INTO proposals (project_id, freelancer_id, offer, days, cover_letter, status, created_at)
SELECT p.id, f.id, x.offer, x.days, x.cover_letter, x.proposal_status, DATE_SUB(NOW(), INTERVAL x.age_days DAY)
FROM (
  SELECT 'Kape Lokal Ordering Website' AS title, 'miguel.cruz@demo.toptunity.local' AS email, 45500 AS offer, 24 AS days, 'I have built ordering and inventory tools for small businesses. I would start with the pickup flow, then test the staff dashboard on mobile.' AS cover_letter, 'pending' AS proposal_status, 1 AS age_days UNION ALL
  SELECT 'Kape Lokal Ordering Website', 'kyla.torres@demo.toptunity.local', 47000, 28, 'I can map the customer journey first and then build the responsive ordering experience in React with a clear handover.', 'pending', 2 UNION ALL
  SELECT 'Clinic Booking Website', 'miguel.cruz@demo.toptunity.local', 59000, 28, 'I will deliver the booking flow and staff schedule with clear validation and a concise setup guide.', 'selected', 58 UNION ALL
  SELECT 'Clinic Booking Website', 'jerome.castillo@demo.toptunity.local', 62000, 32, 'My PHP and MySQL experience fits the requested patient and staff workflows. I can include testing and deployment notes.', 'not_selected', 60 UNION ALL
  SELECT 'Lim Logistics Tracking App', 'ramon.villanueva@demo.toptunity.local', 118000, 55, 'I have delivered Flutter and Firebase apps with status updates. I would stage the driver and customer flows for review.', 'pending', 1 UNION ALL
  SELECT 'Lim Logistics Tracking App', 'jerome.castillo@demo.toptunity.local', 121000, 62, 'I can design the tracking API and data model first, then coordinate the mobile integration with documented endpoints.', 'pending', 2 UNION ALL
  SELECT 'Resort Guest Companion App', 'ramon.villanueva@demo.toptunity.local', 92000, 50, 'I will build the guest request and booking screens in Flutter and provide a test build with release notes.', 'selected', 68 UNION ALL
  SELECT 'Ramos Bakehouse Brand Kit', 'bea.lim@demo.toptunity.local', 14800, 12, 'I will share three visual directions, refine the selected identity, and provide packaging-ready and digital exports.', 'pending', 2 UNION ALL
  SELECT 'Ramos Bakehouse Brand Kit', 'janelle.aquino@demo.toptunity.local', 15500, 15, 'I can connect the brand system to a small set of digital templates and present the concepts in a review-ready file.', 'pending', 3 UNION ALL
  SELECT 'Flores Home Goods Product Set', 'bea.lim@demo.toptunity.local', 11500, 8, 'I will standardize the product imagery and prepare reusable promotional layouts in the same visual system.', 'selected', 51 UNION ALL
  SELECT 'Fitness Studio Member Experience', 'janelle.aquino@demo.toptunity.local', 450, 36, 'I will map the class discovery and booking journey, then prototype the key screens for a quick stakeholder review.', 'pending', 1 UNION ALL
  SELECT 'Fitness Studio Member Experience', 'kyla.torres@demo.toptunity.local', 470, 40, 'I can deliver a clickable Figma prototype with accessible components and a concise interaction specification.', 'pending', 2 UNION ALL
  SELECT 'Northstar Learning Portal Redesign', 'janelle.aquino@demo.toptunity.local', 34000, 20, 'I will simplify course navigation and make the student and parent views easier to scan on smaller screens.', 'selected', 62 UNION ALL
  SELECT 'Green Basket Product Guides', 'ana.mendoza@demo.toptunity.local', 13200, 12, 'I will create a consistent product voice, write the articles, and provide a lightweight SEO checklist.', 'pending', 3 UNION ALL
  SELECT 'Herrera Property Area Guides', 'ana.mendoza@demo.toptunity.local', 17000, 16, 'I will research each area, draft listing copy in the same voice, and share the editable content for review.', 'selected', 75 UNION ALL
  SELECT 'Dizon Resort Social Campaign', 'paolo.garcia@demo.toptunity.local', 410, 30, 'I will prepare the content calendar and campaign variants, then report reach and engagement each week.', 'pending', 2 UNION ALL
  SELECT 'Kape Lokal Launch Campaign', 'paolo.garcia@demo.toptunity.local', 26000, 25, 'I will test local audiences and creative variations, keep weekly notes, and adjust spend based on results.', 'selected', 25 UNION ALL
  SELECT 'Cruz Studio Reels Package', 'noel.bautista@demo.toptunity.local', 21000, 14, 'I will edit a first reel for feedback, then apply the approved caption and title style to the remaining clips.', 'pending', 1 UNION ALL
  SELECT 'Ramos Bakehouse Promo Video', 'noel.bautista@demo.toptunity.local', 14500, 10, 'I will assemble the supplied footage into a warm short profile with readable captions and a clean audio mix.', 'selected', 47 UNION ALL
  SELECT 'Green Basket Inventory Cleanup', 'rhea.santos@demo.toptunity.local', 240, 24, 'I will reconcile the sheet, document any uncertain records, and provide a reusable weekly stock template.', 'pending', 1 UNION ALL
  SELECT 'Northstar Enrollment Records', 'rhea.santos@demo.toptunity.local', 10500, 10, 'I will clean the enrollment list, preserve an audit copy, and build a tracker that staff can update safely.', 'selected', 83
) x
JOIN projects p ON p.title = x.title
JOIN users c ON c.id = p.client_id AND c.email LIKE '%@demo.toptunity.local'
JOIN users f ON f.email = x.email
WHERE NOT EXISTS (
  SELECT 1 FROM proposals old WHERE old.project_id = p.id AND old.freelancer_id = f.id
);

INSERT INTO proposals (project_id, freelancer_id, offer, days, cover_letter, status, created_at)
SELECT p.id, f.id, x.offer, x.days, x.cover_letter, x.proposal_status, DATE_SUB(NOW(), INTERVAL x.age_days DAY)
FROM (
  SELECT 'Northstar Hourly Support' AS title, 'jerome.castillo@demo.toptunity.local' AS email, 520 AS offer, 20 AS days, 'I can maintain the portal in short, reviewable updates and document each change for the learning team.' AS cover_letter, 'selected' AS proposal_status, 8 AS age_days UNION ALL
  SELECT 'Ramos Brand Kit Contract Offer', 'bea.lim@demo.toptunity.local', 14800, 12, 'I will deliver the final logo variations and packaging artwork with source files organized for future edits.', 'selected', 3 UNION ALL
  SELECT 'Green Basket Product Copy Selection', 'ana.mendoza@demo.toptunity.local', 13200, 12, 'I will build a consistent product voice, prepare the descriptions, and provide a short editing guide.', 'selected', 2 UNION ALL
  SELECT 'Green Basket Product Copy Selection', 'rhea.santos@demo.toptunity.local', 13800, 14, 'I can organize the product details first and prepare accurate copy in a clear spreadsheet for review.', 'pending', 4 UNION ALL
  SELECT 'Cruz Fitness Campaign Support', 'paolo.garcia@demo.toptunity.local', 420, 30, 'I will review current campaign performance, create weekly content, and keep the reporting easy to compare.', 'selected', 38 UNION ALL
  SELECT 'Ramos Removed Draft Listing', 'janelle.aquino@demo.toptunity.local', 7600, 10, 'I can prepare a compact brand direction and clear handoff files if this archived brief is restored.', 'pending', 19 UNION ALL
  SELECT 'Noel Closed Social Calendar', 'paolo.garcia@demo.toptunity.local', 11800, 15, 'I can propose a practical schedule with reusable post formats and a simple measurement plan.', 'not_selected', 25 UNION ALL
  SELECT 'Lim Suspended Driver Portal', 'jerome.castillo@demo.toptunity.local', 40500, 28, 'I will map the driver and dispatcher workflows before implementing the portal and its access rules.', 'pending', 17 UNION ALL
  SELECT 'Flores Past Deadline Catalog', 'bea.lim@demo.toptunity.local', 10800, 9, 'I can improve the catalog hierarchy and deliver a consistent visual treatment for product groups.', 'pending', 32 UNION ALL
  SELECT 'Lokal Campaign Reopened after Decline', 'ana.mendoza@demo.toptunity.local', 17500, 18, 'I will prepare the messaging and content plan with review points so the team can adjust early.', 'declined', 5 UNION ALL
  SELECT 'Lokal Campaign Reopened after Decline', 'paolo.garcia@demo.toptunity.local', 18000, 20, 'I can create a measured local launch plan with campaign variations and weekly reporting.', 'pending', 3 UNION ALL
  SELECT 'Dizon Cancelled Resort Guide', 'ana.mendoza@demo.toptunity.local', 8500, 10, 'I can organize the visitor information into useful sections and keep the tone welcoming and concise.', 'withdrawn', 13
) x
JOIN projects p ON p.title = x.title
JOIN users c ON c.id = p.client_id AND c.email LIKE '%@demo.toptunity.local'
JOIN users f ON f.email = x.email
WHERE NOT EXISTS (
  SELECT 1 FROM proposals old WHERE old.project_id = p.id AND old.freelancer_id = f.id
);

-- Escrow and release history for completed projects; a held payment for the ongoing contract.
INSERT INTO payments (project_id, type, amount, service_fee, status, created_at)
SELECT p.id, x.payment_type, x.amount, x.service_fee, x.payment_status, DATE_SUB(NOW(), INTERVAL x.age_days DAY)
FROM (
  SELECT 'Clinic Booking Website' AS title, 'escrow' AS payment_type, 59000 AS amount, 0 AS service_fee, 'paid' AS payment_status, 55 AS age_days UNION ALL
  SELECT 'Clinic Booking Website', 'release', 59000, 5900, 'released', 45 UNION ALL
  SELECT 'Resort Guest Companion App', 'escrow', 92000, 0, 'paid', 65 UNION ALL
  SELECT 'Resort Guest Companion App', 'release', 92000, 9200, 'released', 53 UNION ALL
  SELECT 'Flores Home Goods Product Set', 'escrow', 11500, 0, 'paid', 48 UNION ALL
  SELECT 'Flores Home Goods Product Set', 'release', 11500, 1150, 'released', 39 UNION ALL
  SELECT 'Northstar Learning Portal Redesign', 'escrow', 34000, 0, 'paid', 58 UNION ALL
  SELECT 'Northstar Learning Portal Redesign', 'release', 34000, 3400, 'released', 46 UNION ALL
  SELECT 'Herrera Property Area Guides', 'escrow', 17000, 0, 'paid', 72 UNION ALL
  SELECT 'Herrera Property Area Guides', 'release', 17000, 1700, 'released', 60 UNION ALL
  SELECT 'Ramos Bakehouse Promo Video', 'escrow', 14500, 0, 'paid', 42 UNION ALL
  SELECT 'Ramos Bakehouse Promo Video', 'release', 14500, 1450, 'released', 34 UNION ALL
  SELECT 'Northstar Enrollment Records', 'escrow', 10500, 0, 'paid', 80 UNION ALL
  SELECT 'Northstar Enrollment Records', 'release', 10500, 1050, 'released', 69 UNION ALL
  SELECT 'Kape Lokal Launch Campaign', 'escrow', 26000, 0, 'held', 18
) x
JOIN projects p ON p.title = x.title
JOIN users c ON c.id = p.client_id AND c.email LIKE '%@demo.toptunity.local'
WHERE NOT EXISTS (SELECT 1 FROM payments old WHERE old.project_id = p.id AND old.type = x.payment_type);

-- Completion records for the freelancer dashboards and delivery history.
INSERT INTO project_submissions (project_id, freelancer_id, message, status, review_note, created_at)
SELECT p.id, f.id, x.message, 'approved', x.review_note, DATE_SUB(NOW(), INTERVAL x.age_days DAY)
FROM (
  SELECT 'Clinic Booking Website' AS title, 'Completed patient booking and staff scheduling pages with setup notes.' AS message, 'Clear handover and the staff flow works as discussed.' AS review_note, 44 AS age_days UNION ALL
  SELECT 'Resort Guest Companion App', 'Delivered the guest request flow and Android test build with release notes.', 'The test build was easy to review and the updates were clear.', 52 UNION ALL
  SELECT 'Flores Home Goods Product Set', 'Delivered the revised product image set and editable promotional layouts.', 'Consistent visual treatment across the product collection.', 38 UNION ALL
  SELECT 'Northstar Learning Portal Redesign', 'Delivered the final prototype and annotated component states.', 'The new navigation is much easier for families to follow.', 45 UNION ALL
  SELECT 'Herrera Property Area Guides', 'Delivered the area guides, listing copy, and editable source document.', 'Well-researched writing and quick, thoughtful revisions.', 59 UNION ALL
  SELECT 'Ramos Bakehouse Promo Video', 'Delivered the final short video with captions and social exports.', 'The video feels on brand and is ready to post.', 33 UNION ALL
  SELECT 'Northstar Enrollment Records', 'Delivered the cleaned records, reconciliation notes, and reusable tracker.', 'The tracker is clear and reduced our weekly cleanup time.', 68
) x
JOIN projects p ON p.title = x.title AND p.status = 'completed'
JOIN users c ON c.id = p.client_id AND c.email LIKE '%@demo.toptunity.local'
JOIN users f ON f.id = p.freelancer_id
WHERE NOT EXISTS (SELECT 1 FROM project_submissions old WHERE old.project_id = p.id AND old.status = 'approved');

-- Different client and freelancer reviews on completed work.
INSERT INTO reviews (reviewer_id, reviewee_id, project_id, rating, body, created_at)
SELECT reviewer.id, reviewee.id, p.id, x.rating, x.body, DATE_SUB(NOW(), INTERVAL x.age_days DAY)
FROM (
  SELECT 'Clinic Booking Website' AS title, 'andrea.reyes@demo.toptunity.local' AS reviewer_email, 'miguel.cruz@demo.toptunity.local' AS reviewee_email, 5 AS rating, 'Miguel understood the clinic workflow quickly and delivered a reliable booking flow with a clear handover.' AS body, 43 AS age_days UNION ALL
  SELECT 'Clinic Booking Website', 'miguel.cruz@demo.toptunity.local', 'andrea.reyes@demo.toptunity.local', 5, 'Andrea gave a detailed brief and timely feedback. The project stayed organized from start to finish.', 42 UNION ALL
  SELECT 'Resort Guest Companion App', 'carlo.dizon@demo.toptunity.local', 'ramon.villanueva@demo.toptunity.local', 5, 'The guest request flow is smooth, and Ramon kept us informed throughout testing.', 51 UNION ALL
  SELECT 'Resort Guest Companion App', 'ramon.villanueva@demo.toptunity.local', 'carlo.dizon@demo.toptunity.local', 4, 'Carlo had a clear vision and responded quickly. A few new ideas came in late but we worked them through.', 50 UNION ALL
  SELECT 'Flores Home Goods Product Set', 'mia.flores@demo.toptunity.local', 'bea.lim@demo.toptunity.local', 4, 'The images now feel consistent across the shop. One extra revision was needed, but the final set looks great.', 37 UNION ALL
  SELECT 'Flores Home Goods Product Set', 'bea.lim@demo.toptunity.local', 'mia.flores@demo.toptunity.local', 5, 'Mia supplied excellent references and made decisions quickly, which helped us finish ahead of schedule.', 36 UNION ALL
  SELECT 'Northstar Learning Portal Redesign', 'noel.garcia@demo.toptunity.local', 'janelle.aquino@demo.toptunity.local', 5, 'Janelle made a complicated student portal much easier to understand. The prototype was polished and practical.', 44 UNION ALL
  SELECT 'Northstar Learning Portal Redesign', 'janelle.aquino@demo.toptunity.local', 'noel.garcia@demo.toptunity.local', 5, 'Noel brought useful feedback from both students and parents and kept reviews focused.', 43 UNION ALL
  SELECT 'Herrera Property Area Guides', 'paolo.herrera@demo.toptunity.local', 'ana.mendoza@demo.toptunity.local', 5, 'The neighborhood guides sound natural, are well researched, and match the tone we wanted.', 58 UNION ALL
  SELECT 'Herrera Property Area Guides', 'ana.mendoza@demo.toptunity.local', 'paolo.herrera@demo.toptunity.local', 4, 'Paolo provided clear source material and helpful edits. I would gladly work with him again.', 57 UNION ALL
  SELECT 'Ramos Bakehouse Promo Video', 'liza.ramos@demo.toptunity.local', 'noel.bautista@demo.toptunity.local', 5, 'The final edit captures the bakery perfectly and is ready to share on our social pages.', 32 UNION ALL
  SELECT 'Ramos Bakehouse Promo Video', 'noel.bautista@demo.toptunity.local', 'liza.ramos@demo.toptunity.local', 5, 'Liza shared great footage and gave thoughtful feedback. The collaboration was easy and positive.', 31 UNION ALL
  SELECT 'Northstar Enrollment Records', 'noel.garcia@demo.toptunity.local', 'rhea.santos@demo.toptunity.local', 4, 'Rhea cleaned a large set of records carefully and left useful notes for our staff.', 67 UNION ALL
  SELECT 'Northstar Enrollment Records', 'rhea.santos@demo.toptunity.local', 'noel.garcia@demo.toptunity.local', 5, 'Noel explained the requirements clearly and verified the tracker with the team before sign-off.', 66
) x
JOIN projects p ON p.title = x.title AND p.status = 'completed'
JOIN users c ON c.id = p.client_id AND c.email LIKE '%@demo.toptunity.local'
JOIN users f ON f.id = p.freelancer_id
JOIN users reviewer ON reviewer.email = x.reviewer_email
JOIN users reviewee ON reviewee.email = x.reviewee_email
WHERE NOT EXISTS (
  SELECT 1 FROM reviews old
  WHERE old.project_id = p.id AND old.reviewer_id = reviewer.id AND old.reviewee_id = reviewee.id
);

-- A small set of realistic conversation and notification activity for dashboard presentation.
INSERT INTO messages (sender_id, receiver_id, project_id, body, is_read, created_at)
SELECT sender.id, receiver.id, p.id, x.body, x.is_read, DATE_SUB(NOW(), INTERVAL x.age_hours HOUR)
FROM (
  SELECT 'andrea.reyes@demo.toptunity.local' AS sender_email, 'miguel.cruz@demo.toptunity.local' AS receiver_email, 'Clinic Booking Website' AS title, 'The staff team reviewed the booking flow. We are happy with the final handover, thank you.' AS body, 1 AS is_read, 106 AS age_hours UNION ALL
  SELECT 'miguel.cruz@demo.toptunity.local', 'andrea.reyes@demo.toptunity.local', 'Clinic Booking Website', 'Thanks, Andrea. I have added the setup notes and included the final tested version.', 1, 104 UNION ALL
  SELECT 'carlo.dizon@demo.toptunity.local', 'ramon.villanueva@demo.toptunity.local', 'Resort Guest Companion App', 'Could we review the guest request screen together before the next test build?', 0, 3 UNION ALL
  SELECT 'ramon.villanueva@demo.toptunity.local', 'carlo.dizon@demo.toptunity.local', 'Resort Guest Companion App', 'Absolutely. I will share the updated build and a short list of changes this afternoon.', 0, 1 UNION ALL
  SELECT 'liza.ramos@demo.toptunity.local', 'bea.lim@demo.toptunity.local', 'Ramos Bakehouse Brand Kit', 'The second color direction feels closest to the shop. Can we see it on a paper bag mockup?', 0, 5 UNION ALL
  SELECT 'bea.lim@demo.toptunity.local', 'liza.ramos@demo.toptunity.local', 'Ramos Bakehouse Brand Kit', 'Yes, I will prepare that mockup and send it with the revised logo lockup.', 0, 2
) x
JOIN users sender ON sender.email = x.sender_email
JOIN users receiver ON receiver.email = x.receiver_email
JOIN projects p ON p.title = x.title
JOIN users c ON c.id = p.client_id AND c.email LIKE '%@demo.toptunity.local'
WHERE NOT EXISTS (
  SELECT 1 FROM messages old
  WHERE old.sender_id = sender.id AND old.receiver_id = receiver.id AND old.project_id = p.id AND old.body = x.body
);

INSERT INTO notifications (user_id, category, title, body, is_read, created_at)
SELECT u.id, x.category, x.title, x.body, x.is_read, DATE_SUB(NOW(), INTERVAL x.age_hours HOUR)
FROM (
  SELECT 'andrea.reyes@demo.toptunity.local' AS email, 'responses' AS category, 'Project completed' AS title, 'The Clinic Booking Website has been completed and reviewed.' AS body, 0 AS is_read, 44 AS age_hours UNION ALL
  SELECT 'andrea.reyes@demo.toptunity.local', 'projects', 'New proposal received', 'A freelancer submitted a proposal for the Kape Lokal Ordering Website.', 0, 2 UNION ALL
  SELECT 'miguel.cruz@demo.toptunity.local', 'payments', 'Payment released', 'Your payment for the Clinic Booking Website has been released.', 1, 43 UNION ALL
  SELECT 'bea.lim@demo.toptunity.local', 'responses', 'New review received', 'Mia Flores left a review for your completed product design project.', 0, 36 UNION ALL
  SELECT 'ramon.villanueva@demo.toptunity.local', 'messages', 'New message', 'Carlo Dizon sent a message about the guest companion app.', 0, 3 UNION ALL
  SELECT 'paolo.garcia@demo.toptunity.local', 'projects', 'Contract in progress', 'The Kape Lokal Launch Campaign contract is active.', 1, 18
) x
JOIN users u ON u.email = x.email
WHERE NOT EXISTS (
  SELECT 1 FROM notifications old
  WHERE old.user_id = u.id AND old.title = x.title AND old.body = x.body
);

-- Hour logs and submissions populate the active work, review, and hourly-billing screens.
INSERT INTO work_logs (project_id, freelancer_id, work_date, hours, task, status, review_note, created_at)
SELECT p.id, f.id, DATE_SUB(CURDATE(), INTERVAL x.days_ago DAY), x.hours, x.task, x.status, x.review_note,
       DATE_SUB(NOW(), INTERVAL x.days_ago DAY)
FROM (
  SELECT 'Northstar Hourly Support' AS title, 'jerome.castillo@demo.toptunity.local' AS freelancer_email, 4 AS days_ago, 2.50 AS hours, 'Reviewed error logs and corrected two portal navigation issues.' AS task, 'approved' AS status, NULL AS review_note UNION ALL
  SELECT 'Northstar Hourly Support', 'jerome.castillo@demo.toptunity.local', 2, 2.00, 'Updated the course listing query and added pagination checks.', 'approved', NULL UNION ALL
  SELECT 'Northstar Hourly Support', 'jerome.castillo@demo.toptunity.local', 1, 1.50, 'Prepared a small responsive layout fix for the student dashboard.', 'pending', NULL UNION ALL
  SELECT 'Cruz Fitness Campaign Support', 'paolo.garcia@demo.toptunity.local', 3, 3.00, 'Reviewed campaign results and drafted the next set of audience variations.', 'approved', NULL UNION ALL
  SELECT 'Cruz Fitness Campaign Support', 'paolo.garcia@demo.toptunity.local', 1, 2.00, 'Prepared the weekly content calendar and performance summary.', 'pending', NULL
) x
JOIN projects p ON p.title = x.title
JOIN users c ON c.id = p.client_id AND c.email LIKE '%@demo.toptunity.local'
JOIN users f ON f.email = x.freelancer_email
WHERE NOT EXISTS (
  SELECT 1 FROM work_logs old
  WHERE old.project_id = p.id AND old.freelancer_id = f.id AND old.task = x.task
);

INSERT INTO project_submissions (project_id, freelancer_id, message, status, review_note, created_at)
SELECT p.id, f.id, x.message, x.status, x.review_note, DATE_SUB(NOW(), INTERVAL x.age_days DAY)
FROM (
  SELECT 'Kape Lokal Launch Campaign' AS title, 'paolo.garcia@demo.toptunity.local' AS freelancer_email, 'Shared the first campaign calendar, draft captions, and a short audience test plan for review.' AS message, 'revision' AS status, 'Please include two more weekday variants and clarify the suggested posting times.' AS review_note, 5 AS age_days UNION ALL
  SELECT 'Kape Lokal Launch Campaign', 'paolo.garcia@demo.toptunity.local', 'Updated the campaign calendar with the weekday variants and posting-time notes. The revised captions are ready for review.', 'pending', NULL, 1 UNION ALL
  SELECT 'Northstar Hourly Support', 'jerome.castillo@demo.toptunity.local', 'Completed the portal maintenance items and attached a brief change summary for the learning team.', 'pending', NULL, 1
) x
JOIN projects p ON p.title = x.title
JOIN users c ON c.id = p.client_id AND c.email LIKE '%@demo.toptunity.local'
JOIN users f ON f.email = x.freelancer_email
WHERE NOT EXISTS (
  SELECT 1 FROM project_submissions old
  WHERE old.project_id = p.id AND old.freelancer_id = f.id AND old.message = x.message
);

-- Payment states include active escrow, an hourly refund, and complete client-side references.
INSERT INTO payments (project_id, type, amount, service_fee, status, reference, method, transfer_ref, created_at)
SELECT p.id, x.payment_type, x.amount, x.service_fee, x.payment_status, x.reference, x.method, x.transfer_ref,
       DATE_SUB(NOW(), INTERVAL x.age_days DAY)
FROM (
  SELECT 'Northstar Hourly Support' AS title, 'escrow' AS payment_type, 10400 AS amount, 0 AS service_fee, 'held' AS payment_status, 'DEMO-ESCROW-NS-01' AS reference, 'gcash' AS method, 'DEMO-TRANSFER-NS-01' AS transfer_ref, 8 AS age_days UNION ALL
  SELECT 'Cruz Fitness Campaign Support', 'escrow', 12600, 0, 'held', 'DEMO-ESCROW-CF-01', 'bank', 'DEMO-TRANSFER-CF-01', 38 UNION ALL
  SELECT 'Dizon Cancelled Resort Guide', 'escrow', 9000, 0, 'paid', 'DEMO-ESCROW-DR-01', 'gcash', 'DEMO-TRANSFER-DR-01', 12 UNION ALL
  SELECT 'Dizon Cancelled Resort Guide', 'refund', 9000, 0, 'refunded', 'DEMO-REFUND-DR-01', 'gcash', 'DEMO-TRANSFER-DR-02', 10
) x
JOIN projects p ON p.title = x.title
JOIN users c ON c.id = p.client_id AND c.email LIKE '%@demo.toptunity.local'
WHERE NOT EXISTS (
  SELECT 1 FROM payments old WHERE old.project_id = p.id AND old.reference = x.reference
);

-- Withdrawals show pending, completed, and rejected states for the freelancer money screens.
INSERT INTO withdrawals (freelancer_id, method, account, amount, status, created_at, processed_at, reference)
SELECT u.id, x.method, x.account, x.amount, x.status, DATE_SUB(NOW(), INTERVAL x.age_days DAY),
       CASE WHEN x.processed_at IS NULL THEN NULL ELSE DATE_SUB(NOW(), INTERVAL x.processed_at DAY) END,
       x.reference
FROM (
  SELECT 'ana.mendoza@demo.toptunity.local' AS email, 'gcash' AS method, 'DEMO-GCASH-ANA-01' AS account, 2500 AS amount, 'processed' AS status, 35 AS age_days, 34 AS processed_at, 'DEMO-WD-ANA-01' AS reference UNION ALL
  SELECT 'ana.mendoza@demo.toptunity.local', 'bank', 'DEMO-BANK-ANA-02', 5000, 'pending', 2, NULL, NULL UNION ALL
  SELECT 'ana.mendoza@demo.toptunity.local', 'gcash', 'DEMO-GCASH-ANA-03', 700, 'rejected', 20, NULL, NULL
) x
JOIN users u ON u.email = x.email
WHERE NOT EXISTS (
  SELECT 1 FROM withdrawals old
  WHERE old.freelancer_id = u.id AND old.account = x.account AND old.amount = x.amount
);

-- Open and resolved moderation records give the administrator dashboards real workflow states.
INSERT INTO disputes (project_id, filed_by, reason, details, status, decision, created_at)
SELECT p.id, u.id, x.reason, x.details, x.status, x.decision, DATE_SUB(NOW(), INTERVAL x.age_days DAY)
FROM (
  SELECT 'Kape Lokal Launch Campaign' AS title, 'andrea.reyes@demo.toptunity.local' AS email, 'Work scope clarification' AS reason, 'The latest campaign draft still misses two agreed content variants. Please review the submitted scope and delivery notes before releasing the held funds.' AS details, 'open' AS status, NULL AS decision, 1 AS age_days UNION ALL
  SELECT 'Clinic Booking Website', 'mark.santos@demo.toptunity.local', 'Delivery confirmation', 'The booking website was accepted after the clinic staff verified the appointment request and scheduling flows.', 'resolved', 'release_to_freelancer', 40
) x
JOIN projects p ON p.title = x.title
JOIN users c ON c.id = p.client_id AND c.email LIKE '%@demo.toptunity.local'
JOIN users u ON u.email = x.email
WHERE NOT EXISTS (
  SELECT 1 FROM disputes old WHERE old.project_id = p.id AND old.filed_by = u.id AND old.reason = x.reason
);

INSERT INTO reports (reporter_id, reported_user_id, type, reason, details, status, created_at)
SELECT reporter.id, reported.id, x.report_type, x.reason, x.details, x.status, DATE_SUB(NOW(), INTERVAL x.age_days DAY)
FROM (
  SELECT 'andrea.reyes@demo.toptunity.local' AS reporter_email, 'paolo.garcia@demo.toptunity.local' AS reported_email, 'user' AS report_type, 'Profile information needs review' AS reason, 'Please verify that the listed campaign credentials accurately describe prior work before this profile is promoted.' AS details, 'pending' AS status, 2 AS age_days UNION ALL
  SELECT 'mark.santos@demo.toptunity.local', 'miguel.cruz@demo.toptunity.local', 'project', 'Potentially misleading project update', 'The progress note appears to describe a different project. Please review the attached context and confirm the correct record.', 'resolved', 25 UNION ALL
  SELECT 'mia.flores@demo.toptunity.local', 'bea.lim@demo.toptunity.local', 'review', 'Review wording concern', 'A review mentions personal contact information that should not be displayed publicly.', 'dismissed', 18
) x
JOIN users reporter ON reporter.email = x.reporter_email
JOIN users reported ON reported.email = x.reported_email
WHERE NOT EXISTS (
  SELECT 1 FROM reports old
  WHERE old.reporter_id = reporter.id AND old.type = x.report_type AND old.reason = x.reason AND old.details = x.details
);

INSERT INTO risk_alerts (source, project_id, user_id, amount, reason, status, created_at)
SELECT x.source, p.id, u.id, x.amount, x.reason, x.status, DATE_SUB(NOW(), INTERVAL x.age_days DAY)
FROM (
  SELECT 'project' AS source, 'Lim Logistics Tracking App' AS title, 'grace.lim@demo.toptunity.local' AS email, 125000 AS amount, 'High project budget: review the scope and payment plan.' AS reason, 'new' AS status, 2 AS age_days UNION ALL
  SELECT 'proposal', 'Lim Logistics Tracking App', 'jerome.castillo@demo.toptunity.local', 121000, 'Proposal amount is unusually high compared with the posted project budget.', 'reviewed', 1 UNION ALL
  SELECT 'contract', 'Northstar Hourly Support', 'jerome.castillo@demo.toptunity.local', 10400, 'Hourly contract maximum is high; confirm the agreed hours and rate.', 'new', 8
) x
JOIN projects p ON p.title = x.title
JOIN users c ON c.id = p.client_id AND c.email LIKE '%@demo.toptunity.local'
JOIN users u ON u.email = x.email
WHERE NOT EXISTS (
  SELECT 1 FROM risk_alerts old
  WHERE old.source = x.source AND old.project_id = p.id AND old.user_id = u.id AND old.reason = x.reason
);

-- Saved items exercise both freelancer and project bookmark lists.
INSERT IGNORE INTO saved_items (user_id, kind, item_id, created_at)
SELECT u.id, x.kind,
       CASE WHEN x.kind = 'freelancer' THEN 5000 + item.id ELSE 1000 + item.id END,
       DATE_SUB(NOW(), INTERVAL x.age_days DAY)
FROM (
  SELECT 'andrea.reyes@demo.toptunity.local' AS saver_email, 'freelancer' AS kind, 'miguel.cruz@demo.toptunity.local' AS item_email, NULL AS item_title, 4 AS age_days UNION ALL
  SELECT 'liza.ramos@demo.toptunity.local', 'freelancer', 'bea.lim@demo.toptunity.local', NULL, 2 UNION ALL
  SELECT 'miguel.cruz@demo.toptunity.local', 'project', NULL, 'Lim Logistics Tracking App', 3 UNION ALL
  SELECT 'rhea.santos@demo.toptunity.local', 'project', NULL, 'Kape Lokal Ordering Website', 1
) x
JOIN users u ON u.email = x.saver_email
JOIN users saver ON saver.id = u.id
LEFT JOIN users freelancer ON freelancer.email = x.item_email
LEFT JOIN projects project_item ON project_item.title = x.item_title
LEFT JOIN users project_client ON project_client.id = project_item.client_id AND project_client.email LIKE '%@demo.toptunity.local'
JOIN (
  SELECT id, 'freelancer' AS kind, email AS item_email, NULL AS item_title FROM users
  UNION ALL
  SELECT id, 'project' AS kind, NULL AS item_email, title AS item_title FROM projects
) item ON item.kind = x.kind AND (
  (x.kind = 'freelancer' AND item.item_email = x.item_email)
  OR (x.kind = 'project' AND item.item_title = x.item_title)
)
WHERE u.email LIKE '%@demo.toptunity.local'
  AND ((x.kind = 'freelancer' AND freelancer.id IS NOT NULL)
       OR (x.kind = 'project' AND project_item.id IS NOT NULL AND project_client.id IS NOT NULL));

INSERT INTO platform_reviews (user_id, rating, body, status, created_at)
SELECT u.id, x.rating, x.body, x.status, DATE_SUB(NOW(), INTERVAL x.age_days DAY)
FROM (
  SELECT 'andrea.reyes@demo.toptunity.local' AS email, 5 AS rating, 'The project milestones and payment history are easy to follow, and the freelancer communication tools have been useful for our small team.' AS body, 'published' AS status, 30 AS age_days UNION ALL
  SELECT 'miguel.cruz@demo.toptunity.local', 4, 'I appreciate having the project details, messages, and delivery review in one place. The workflow is clear for client handoffs.', 'new', 5 UNION ALL
  SELECT 'bea.lim@demo.toptunity.local', 3, 'The platform is straightforward to use, although I would like more portfolio organization options as my client work grows.', 'hidden', 15
) x
JOIN users u ON u.email = x.email
WHERE NOT EXISTS (SELECT 1 FROM platform_reviews old WHERE old.user_id = u.id);

-- Contact requests have no user foreign key, so cleanup removes them by demo email.
INSERT INTO contact_inquiries (name, email, subject, message, reply, status, created_at, responded_at)
SELECT x.name, x.email, x.subject, x.message, x.reply, x.status,
       DATE_SUB(NOW(), INTERVAL x.age_days DAY),
       CASE WHEN x.status = 'responded' THEN DATE_SUB(NOW(), INTERVAL x.responded_days DAY) ELSE NULL END
FROM (
  SELECT 'Jamie Demo' AS name, 'jamie.contact@demo.toptunity.local' AS email, 'Question about project billing' AS subject, 'Could you explain when funds move from held escrow to a freelancer after a client approves the delivery?' AS message, 'Funds remain in escrow until the client approves the submitted work, then the release appears in the payment history.' AS reply, 'responded' AS status, 9 AS age_days, 8 AS responded_days UNION ALL
  SELECT 'Taylor Demo', 'taylor.contact@demo.toptunity.local', 'Portfolio upload help', 'I would like to know which image formats are supported for freelancer portfolio samples.', NULL, 'new', 1, NULL
) x
WHERE NOT EXISTS (
  SELECT 1 FROM contact_inquiries old
  WHERE old.email = x.email AND old.subject = x.subject AND old.message = x.message
);

-- Seed safe references to the shared demo upload images; cleanup deletes only these rows.
INSERT INTO attachments (owner_type, owner_id, user_id, label, category, original_name, stored_name, size_label, file_type, created_at)
SELECT 'portfolio', u.id, u.id, x.label, x.category, x.original_name, x.stored_name, 'Demo image', 'image',
       DATE_SUB(NOW(), INTERVAL x.age_days DAY)
FROM (
  SELECT 'miguel.cruz@demo.toptunity.local' AS email, 'Ordering dashboard concept' AS label, 'Web Development' AS category, 'ordering-dashboard.png' AS original_name, 'demo-pf-01.png' AS stored_name, 20 AS age_days UNION ALL
  SELECT 'miguel.cruz@demo.toptunity.local', 'Inventory workflow' , 'Web Development', 'inventory-workflow.png', 'demo-pf-02.png', 16 UNION ALL
  SELECT 'bea.lim@demo.toptunity.local', 'Bakery identity system', 'Graphic Design', 'bakery-identity.png', 'demo-pf-03.png', 14 UNION ALL
  SELECT 'janelle.aquino@demo.toptunity.local', 'Mobile booking prototype', 'UI/UX Design', 'booking-prototype.png', 'demo-pf-04.png', 12 UNION ALL
  SELECT 'ana.mendoza@demo.toptunity.local', 'Product copy sample', 'Writing and Content', 'product-copy-sample.png', 'demo-pf-05.png', 10 UNION ALL
  SELECT 'paolo.garcia@demo.toptunity.local', 'Campaign reporting sample', 'Digital Marketing', 'campaign-report.png', 'demo-pf-06.png', 8
) x
JOIN users u ON u.email = x.email
WHERE NOT EXISTS (
  SELECT 1 FROM attachments old
  WHERE old.owner_type = 'portfolio' AND old.owner_id = u.id AND old.stored_name = x.stored_name
);

INSERT INTO attachments (owner_type, owner_id, user_id, label, category, original_name, stored_name, size_label, file_type, created_at)
SELECT x.owner_type, 1000 + p.id, u.id, x.label, x.category, x.original_name, x.stored_name, 'Demo image', 'image',
       DATE_SUB(NOW(), INTERVAL x.age_days DAY)
FROM (
  SELECT 'project' AS owner_type, 'Kape Lokal Ordering Website' AS title, 'andrea.reyes@demo.toptunity.local' AS email, 'Ordering references' AS label, 'Project brief' AS category, 'ordering-references.png' AS original_name, 'demo-pf-07.png' AS stored_name, 3 AS age_days UNION ALL
  SELECT 'project', 'Ramos Brand Kit Contract Offer', 'liza.ramos@demo.toptunity.local', 'Packaging references', 'Design brief', 'packaging-references.png', 'demo-pf-08.png', 3 UNION ALL
  SELECT 'deliverable', 'Clinic Booking Website', 'miguel.cruz@demo.toptunity.local', 'Final booking flow preview', 'Final delivery', 'booking-flow.png', 'demo-pf-09.png', 44 UNION ALL
  SELECT 'deliverable', 'Kape Lokal Launch Campaign', 'paolo.garcia@demo.toptunity.local', 'Campaign calendar preview', 'Work submission', 'campaign-calendar.png', 'demo-pf-10.png', 1
) x
JOIN projects p ON p.title = x.title
JOIN users c ON c.id = p.client_id AND c.email LIKE '%@demo.toptunity.local'
JOIN users u ON u.email = x.email
WHERE NOT EXISTS (
  SELECT 1 FROM attachments old
  WHERE old.owner_type = x.owner_type AND old.owner_id = 1000 + p.id AND old.stored_name = x.stored_name
);

INSERT INTO attachments (owner_type, owner_id, user_id, label, category, original_name, stored_name, size_label, file_type, created_at)
SELECT 'report', r.id, u.id, 'Supporting screenshot', 'Report evidence', 'report-context.png', 'demo-pf-02.png', 'Demo image', 'image', r.created_at
FROM reports r
JOIN users u ON u.id = r.reporter_id
WHERE u.email = 'andrea.reyes@demo.toptunity.local'
  AND r.reason = 'Profile information needs review'
  AND NOT EXISTS (
    SELECT 1 FROM attachments old
    WHERE old.owner_type = 'report' AND old.owner_id = r.id AND old.stored_name = 'demo-pf-02.png'
  );

INSERT INTO attachments (owner_type, owner_id, user_id, label, category, original_name, stored_name, size_label, file_type, created_at)
SELECT 'dispute', d.id, u.id, 'Delivery review evidence', 'Dispute evidence', 'delivery-review.png', 'demo-pf-10.png', 'Demo image', 'image', d.created_at
FROM disputes d
JOIN users u ON u.id = d.filed_by
JOIN projects p ON p.id = d.project_id
WHERE p.title = 'Kape Lokal Launch Campaign'
  AND NOT EXISTS (
    SELECT 1 FROM attachments old
    WHERE old.owner_type = 'dispute' AND old.owner_id = d.id AND old.stored_name = 'demo-pf-10.png'
  );

-- Persistent audit events power the administrator activity page and project timelines.
INSERT INTO audit_logs (user_id, action, target, created_at)
SELECT u.id, x.action, x.target, x.created_at
FROM (
  SELECT p.client_id AS user_id, 'select freelancer' AS action,
         CONCAT('project #', p.id, ' proposal #', pr.id) AS target,
         DATE_SUB(p.contract_sent_at, INTERVAL 1 HOUR) AS created_at
  FROM projects p
  JOIN proposals pr ON pr.project_id = p.id AND pr.freelancer_id = p.freelancer_id AND pr.status = 'selected'
  WHERE p.contract_status IN ('pending', 'active', 'completed')
    AND p.client_id IN (SELECT id FROM users WHERE email LIKE '%@demo.toptunity.local')
  UNION ALL
  SELECT p.client_id, 'send contract', CONCAT('project #', p.id, ' ₱', FORMAT(p.agreed_amount, 0)), p.contract_sent_at
  FROM projects p
  WHERE p.contract_status IN ('pending', 'active', 'completed')
    AND p.client_id IN (SELECT id FROM users WHERE email LIKE '%@demo.toptunity.local')
  UNION ALL
  SELECT p.freelancer_id, 'accept contract', CONCAT('project #', p.id), p.start_date
  FROM projects p
  WHERE p.contract_status IN ('active', 'completed')
    AND p.freelancer_id IS NOT NULL
    AND p.client_id IN (SELECT id FROM users WHERE email LIKE '%@demo.toptunity.local')
  UNION ALL
  SELECT p.freelancer_id, 'submit work', CONCAT('project #', 1000 + p.id), sub.created_at
  FROM project_submissions sub
  JOIN projects p ON p.id = sub.project_id
  WHERE sub.status IN ('pending', 'approved')
    AND p.freelancer_id = sub.freelancer_id
    AND p.client_id IN (SELECT id FROM users WHERE email LIKE '%@demo.toptunity.local')
  UNION ALL
  SELECT u.id, CONCAT('withdrawal ', w.status), CONCAT('request #', w.id, ' ₱', FORMAT(w.amount, 0)), w.created_at
  FROM withdrawals w
  JOIN users u ON u.id = w.freelancer_id
  WHERE u.email LIKE '%@demo.toptunity.local'
) x
JOIN users u ON u.id = x.user_id
WHERE x.created_at IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM audit_logs old
    WHERE old.user_id = x.user_id AND old.action = x.action AND old.target = x.target
  );

INSERT INTO notifications (user_id, category, title, body, is_read, created_at)
SELECT u.id, x.category, x.title, x.body, x.is_read, DATE_SUB(NOW(), INTERVAL x.age_hours HOUR)
FROM (
  SELECT 'alert' AS category, 'Risk alert needs review' AS title, 'A high-budget project and contract were flagged for administrator review.' AS body, 0 AS is_read, 2 AS age_hours UNION ALL
  SELECT 'alert', 'New report received', 'A member submitted a profile report that is waiting for review.', 0, 3 UNION ALL
  SELECT 'contact', 'New contact inquiry', 'A demo visitor asked a question about portfolio uploads.', 1, 24
) x
JOIN users u ON u.email = 'admin@demo.toptunity.local'
WHERE NOT EXISTS (
  SELECT 1 FROM notifications old
  WHERE old.user_id = u.id AND old.title = x.title AND old.body = x.body
);
