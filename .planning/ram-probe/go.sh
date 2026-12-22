# usage: go.sh SECONDS TAG  (Studio stopped, muted): both delays, then the table
cd "$(dirname "$0")"
SID='"studio_id":"35312c13-cfa7-4cbf-8647-61919b15c02b"'
python ../../tools/studio_cli.py start_stop_play "{$SID,\"is_start\":true}"
python run.py '[{"cfg":{"cond":"normal50","seed":11,"mySpeed":106,"radius":{"A":15,"B":20},"lead":0.36},"net":[25,3,25,3]},{"cfg":{"cond":"fast110","seed":12,"mySpeed":150,"botSpeed":150,"radius":{"A":15,"B":20},"lead":0.45},"net":[55,5,55,5]}]' $1 $2
python join.py $2
