USE user_funnel_demo;

INSERT INTO users (signup_date, country, acquisition_channel) VALUES
('2025-01-01', 'Canada', 'Paid Ads'),
('2025-01-02', 'Canada', 'Organic'),
('2025-01-03', 'Canada', 'Referral'),
('2025-01-03', 'Canada', 'Paid Ads'),
('2025-01-04', 'USA',    'Affiliate'),
('2025-01-04', 'Canada', 'Paid Ads'),
('2025-01-05', 'Canada', 'Organic'),
('2025-01-05', 'Canada', 'Referral');

INSERT INTO kyc_verifications (user_id, verified_at, status) VALUES
(1, '2025-01-01 10:00:00', 'approved'),
(2, '2025-01-02 11:30:00', 'approved'),
(3, '2025-01-04 09:15:00', 'rejected'),
(4, '2025-01-03 15:00:00', 'approved'),
(5, '2025-01-05 12:00:00', 'approved'),
(6, '2025-01-04 14:00:00', 'pending');

INSERT INTO deposits (user_id, amount, deposit_time, payment_method) VALUES
(1, 50.00, '2025-01-01 12:00:00', 'Credit Card'),
(1, 25.00, '2025-01-02 16:00:00', 'Credit Card'),
(2, 30.00, '2025-01-03 09:00:00', 'PayPal'),
(4, 100.00,'2025-01-04 18:30:00', 'Credit Card'),
(5, 20.00, '2025-01-06 10:00:00', 'Debit'),
(7, 15.00, '2025-01-06 20:00:00', 'Credit Card');

INSERT INTO bets (user_id, bet_time, stake_amount, game_type) VALUES
(1, '2025-01-01 13:00:00', 10.00, 'Casino'),
(1, '2025-01-01 14:00:00', 15.00, 'Casino'),
(2, '2025-01-03 10:00:00', 5.00,  'Sportsbook'),
(4, '2025-01-04 19:00:00', 20.00, 'Casino'),
(4, '2025-01-05 20:00:00', 30.00, 'Sportsbook'),
(5, '2025-01-06 11:00:00', 5.00,  'Casino'),
(7, '2025-01-06 21:00:00', 10.00, 'Casino');
