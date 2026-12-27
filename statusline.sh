#!/usr/bin/env bash
# Claude Code status line, two rows:
#   model · effort · 5-hour usage · weekly usage
#   session name · session id
# Claude Code pipes session data as JSON on stdin; fields are documented at
# https://code.claude.com/docs/en/statusline
# The usage figures only exist after the first reply of a session, so they
# show "--" until then.

exec jq -r '
  def esc(c): "\u001b[" + c + "m";
  def dim(s): esc("2") + s + esc("0");

  # usage colour: green below 50%, yellow below 80%, red from 80%
  def usage($name; $w; $fmt):
    if ($w | type) == "object" and ($w.used_percentage | type) == "number" then
      ($w.used_percentage | round) as $p
      | (if $p >= 80 then "31" elif $p >= 50 then "33" else "32" end) as $c
      | $name + " " + esc($c) + "\($p)%" + esc("0")
        + (if ($w.resets_at | type) == "number"
           then dim(" resets " + ($w.resets_at | strflocaltime($fmt)))
           else "" end)
    else
      $name + " " + dim("--")
    end;

  # line 1: model | effort | 5-hour usage | weekly usage
  ( [ esc("1;36") + (.model.display_name // .model.id // "model ?") + esc("0"),
      (if .effort.level then "effort " + esc("1") + .effort.level + esc("0") else empty end),
      usage("5h"; .rate_limits.five_hour; "%H:%M"),
      usage("week"; .rate_limits.seven_day; "%a %H:%M")
    ] | join(dim(" | ")) ),

  # line 2: session name | session id  (a session has no name until /rename)
  ( [ "session " + (if (.session_name | type) == "string" and .session_name != ""
                    then esc("1") + .session_name + esc("0")
                    else dim("unnamed") end),
      "id " + (if (.session_id | type) == "string" and .session_id != ""
               then .session_id else dim("--") end)
    ] | join(dim(" | ")) )
'
