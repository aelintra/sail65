-- Factory RINGALL used outcome=Operator while SYSOP=RINGALL and the
-- tenant operator is "System Operator" → RINGALL re-rings itself forever
-- when no phones are registered. Change only the factory loop default;
-- leave any site that already set a different RINGALL outcome alone.
UPDATE speed
SET outcome = 'Hangup', outcomerouteclass = '101'
WHERE pkey = 'RINGALL' AND outcome = 'Operator';
