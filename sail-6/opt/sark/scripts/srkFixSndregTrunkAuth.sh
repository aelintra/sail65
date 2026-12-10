#!/bin/bash
#
# One-off upgrade fix for send-registration (SND) PJSIP trunks created from the
# pre-6.5.0-28 sark_pjsip_trunk_sndreg.tmpl, which put auth= on the endpoint.
# auth= makes Asterisk challenge the provider's inbound requests and leaves
# outbound INVITEs without credentials; it must be outbound_auth=.
#
# Only endpoint sections whose name also has a type=registration section are
# changed, so RCV (accept registration) trunks keep their inbound auth=.
# Strips CRs left by browser edits. Idempotent; safe to re-run.
#
AST=/etc/asterisk
changed=0

fix_file() {
	local f="$1"
	local tmp
	tmp=$(mktemp) || return 1
	awk '
		{ sub(/\r$/, "") }
		NR == FNR {
			if ($0 ~ /^\[/) { sect = $0 }
			else if ($0 ~ /^type[ \t]*=[ \t]*registration/) { sndreg[sect] = 1 }
			next
		}
		function flush(   i, hasout) {
			hasout = 0
			if (isep && (cur in sndreg)) {
				for (i = 1; i <= n; i++) if (buf[i] ~ /^outbound_auth[ \t]*=/) hasout = 1
				for (i = 1; i <= n; i++) {
					if (buf[i] ~ /^auth[ \t]*=/) {
						if (hasout) continue
						sub(/^auth/, "outbound_auth", buf[i])
					}
					print buf[i]
				}
			}
			else for (i = 1; i <= n; i++) print buf[i]
			n = 0; isep = 0
		}
		/^\[/ { flush(); cur = $0 }
		/^type[ \t]*=[ \t]*endpoint/ { isep = 1 }
		{ buf[++n] = $0 }
		END { flush() }
	' "$f" "$f" > "$tmp"
	if [ -s "$tmp" ] && ! cmp -s "$f" "$tmp"; then
		cat "$tmp" > "$f"
		echo "srkFixSndregTrunkAuth: updated $f"
		changed=1
	fi
	rm -f "$tmp"
}

for f in "$AST"/sark_pjsip_*_trunk.conf "$AST"/sark_pjsip_ready_trunks.conf; do
	[ -f "$f" ] || continue
	grep -q '^type[[:space:]]*=[[:space:]]*registration' "$f" || continue
	fix_file "$f"
done

if [ "$changed" = 1 ] && /usr/sbin/asterisk -rx 'core show version' >/dev/null 2>&1; then
	/usr/sbin/asterisk -rx 'module reload res_pjsip.so' >/dev/null 2>&1 || true
fi

exit 0
