<?php

    require_once dirname(__DIR__) . '/srkDbClass';

    $var = array('outbound' => 0, 'inbound' => 0, 'internal' => 0);

    // Load configured trunk names so direction is classified by channel rather
    // than src/dst length (which breaks on outbound CLI rewriting, inbound DDIs,
    // and 5-digit numbers).
    $patterns = array();
    try {
        $sarkdb = DB::getInstance();
        $sql = "SELECT li.pkey, li.peername, ca.technology "
             . "FROM lineio li INNER JOIN carrier ca ON li.carrier = ca.pkey "
             . "WHERE ca.carriertype NOT IN ('DiD', 'CLID', 'Class')";
        foreach ($sarkdb->query($sql) as $row) {
            $tech = strtoupper(trim((string) $row['technology']));
            $prefixes = ($tech === 'SIP' || $tech === 'PJSIP')
                ? array('PJSIP', 'SIP')
                : ($tech !== '' ? array($tech) : array());
            if (!$prefixes) {
                continue;
            }
            foreach (array($row['peername'], $row['pkey']) as $name) {
                $name = trim((string) $name);
                if ($name === '') {
                    continue;
                }
                $escaped = str_replace(array('!', '%', '_'), array('!!', '!%', '!_'), $name);
                foreach ($prefixes as $prefix) {
                    $patterns[$prefix . '/' . $escaped . '-%'] = true;
                }
            }
        }
    } catch (PDOException $e) {
        syslog(LOG_WARNING, "cdrcount.php sark.db failed: " . $e->getMessage());
    } finally {
        DB::closeInstance();
    }
    $patterns = array_keys($patterns);

    $servername = "localhost";
    $username = "asterisk";
    $password = "aster1sk";

    try {
        $pdo = new PDO("mysql:host=$servername;dbname=asterisk", $username, $password);
        $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);

        if ($patterns) {
            $chTrunk = implode(' OR ', array_fill(0, count($patterns), "channel LIKE ? ESCAPE '!'"));
            $dstTrunk = implode(' OR ', array_fill(0, count($patterns), "dstchannel LIKE ? ESCAPE '!'"));
            $params = array_merge($patterns, $patterns);
        } else {
            $chTrunk = '0';
            $dstTrunk = '0';
            $params = array();
        }

        // Deduplicate per channel (inbound/internal) and per dstchannel (outbound)
        // so Asterisk 12+ parallel ring-group fan-out rows are counted once, and
        // every billable outbound trunk leg (including forwards) is counted.
        $sql = "SELECT "
             . "  COUNT(DISTINCT CASE WHEN is_in THEN channel END) AS inbound, "
             . "  COUNT(DISTINCT CASE WHEN is_out THEN dstchannel END) AS outbound, "
             . "  COUNT(DISTINCT CASE WHEN NOT is_in AND NOT is_out "
             . "                           AND channel <> '' AND dstchannel <> '' "
             . "                           AND channel NOT LIKE 'Local/%' "
             . "                      THEN channel END) AS internal "
             . "FROM ( "
             . "  SELECT channel, dstchannel, "
             . "         ($chTrunk) AS is_in, "
             . "         ($dstTrunk) AS is_out "
             . "  FROM cdr "
             . "  WHERE calldate >= CURDATE() "
             . ") t";
        $rets = $pdo->prepare($sql);
        $rets->execute($params);
        $row = $rets->fetch(PDO::FETCH_ASSOC);
        if ($row) {
            $var['outbound'] = (int) $row['outbound'];
            $var['inbound'] = (int) $row['inbound'];
            $var['internal'] = (int) $row['internal'];
        }
    } catch (PDOException $e) {
        syslog(LOG_WARNING, "Connection failed: " . $e->getMessage());
    }
    $pdo = null;

    echo json_encode($var, JSON_NUMERIC_CHECK);
?>