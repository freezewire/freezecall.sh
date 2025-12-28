#!/bin/sh
T=freezecall-1
U=https://ntfy.sh/$T
W=80
C=" .:-=+*#%@"

f() {
ffmpeg -loglevel quiet -f video4linux2 -i /dev/video0 \
-vf scale=$W:-1,format=gray -frames:v 1 -f rawvideo - |
awk -v w=$W -v c="$C" '
{for(i=1;i<=length;i++){
v=index("\
\001\002\003\004\005\006\007\010\011\012\013\014\015\016\017\
\020\021\022\023\024\025\026\027\030\031\032\033\034\035\036\037\
 !\"#$%&'\''()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[\\]^_\
`abcdefghijklmnopqrstuvwxyz{|}~",substr($0,i,1))-1
printf substr(c,int(v/256*length(c))+1,1)
if(i%w==0)print ""}}'
}

[ "$1" = send ] && while :;do f|curl -sXPOST --data-binary @- $U;sleep .5;done
[ "$1" = recv ] && curl -s $U/raw | while read l;do clear;echo "$l";done
