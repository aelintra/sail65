#!/bin/bash
#
# Ensure system ODBC DSN + Asterisk Adaptive ODBC includes for SAIL CDR.
# Safe to re-run (postinst, Commit, platform restore).
#
set -e

AST=/etc/asterisk
ODBC_INI=/etc/odbc.ini

# Prefer MariaDB Unicode driver name from odbc-mariadb; fall back sensibly.
# odbcinst -q -d prints names like [MariaDB Unicode] — strip brackets.
DRIVER=
if command -v odbcinst >/dev/null 2>&1; then
	_drivers=$(odbcinst -q -d 2>/dev/null | tr -d '[]\r')
	if echo "$_drivers" | grep -qx 'MariaDB Unicode'; then
		DRIVER='MariaDB Unicode'
	elif echo "$_drivers" | grep -qx 'MariaDB'; then
		DRIVER='MariaDB'
	else
		DRIVER=$(echo "$_drivers" | head -1)
	fi
	unset _drivers
fi
if [ -z "$DRIVER" ]; then
	DRIVER='MariaDB Unicode'
fi

# Merge [sail-cdr] into /etc/odbc.ini (do not wipe unrelated DSNs).
mkdir -p "$(dirname "$ODBC_INI")"
touch "$ODBC_INI"
if grep -q '^\[sail-cdr\]' "$ODBC_INI" 2>/dev/null; then
	# Rewrite section in place via temp file
	awk -v drv="$DRIVER" '
		BEGIN { skip=0 }
		/^\[sail-cdr\]/ { skip=1; next }
		/^\[/ { if (skip) skip=0 }
		!skip { print }
		END {
			print "[sail-cdr]"
			print "Description = SAIL Asterisk CDR"
			print "Driver = " drv
			print "SERVER = 127.0.0.1"
			print "PORT = 3306"
			print "DATABASE = asterisk"
			print "OPTION = 3"
		}
	' "$ODBC_INI" > "$ODBC_INI.sail.tmp"
	mv -f "$ODBC_INI.sail.tmp" "$ODBC_INI"
else
	{
		echo ""
		echo "[sail-cdr]"
		echo "Description = SAIL Asterisk CDR"
		echo "Driver = $DRIVER"
		echo "SERVER = 127.0.0.1"
		echo "PORT = 3306"
		echo "DATABASE = asterisk"
		echo "OPTION = 3"
	} >> "$ODBC_INI"
fi

# Asterisk includes
[ -e "$AST/res_odbc.conf" ] || touch "$AST/res_odbc.conf"
grep -q '#include sark_res_odbc.conf' "$AST/res_odbc.conf" || \
	echo '#include sark_res_odbc.conf' >> "$AST/res_odbc.conf"

[ -e "$AST/cdr_adaptive_odbc.conf" ] || touch "$AST/cdr_adaptive_odbc.conf"
grep -q '#include sark_cdr_adaptive_odbc.conf' "$AST/cdr_adaptive_odbc.conf" || \
	echo '#include sark_cdr_adaptive_odbc.conf' >> "$AST/cdr_adaptive_odbc.conf"

# Ensure platform copies are present if missing (upgrade / wipe)
PLATFORM=/opt/sark/cache/asterisk-platform
for f in sark_res_odbc.conf sark_cdr_adaptive_odbc.conf; do
	if [ ! -f "$AST/$f" ] && [ -f "$PLATFORM/$f" ]; then
		cp -a "$PLATFORM/$f" "$AST/$f"
		chown asterisk:asterisk "$AST/$f" 2>/dev/null || true
		chmod 664 "$AST/$f" 2>/dev/null || true
	fi
done

exit 0
