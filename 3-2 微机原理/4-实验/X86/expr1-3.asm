; 定义数据段
DATAS  SEGMENT
     LAST DB 70
     D1    DB ?
     D2    DB ?
DATAS  ENDS
 
; 定义代码段
CODES  SEGMENT
     ASSUME    CS:CODES,DS:DATAS
     
START:
     MOV  AX,DATAS
     MOV  DS,AX

BEGIN:     MOV  AH,2CH
     INT 21H	;读取当前时间
     CMP DH,LAST
     JZ BEGIN	;没有变化，重新读取当前时间
     MOV LAST,DH	;如果有变化，更新当前时间

     MOV AH,2
     MOV DL,08
     INT 21H	;删除8个字符
     INT 21H	;删除8个字符
     INT 21H	;删除8个字符
     INT 21H	;删除8个字符
     INT 21H	;删除8个字符
     INT 21H	;删除8个字符
     INT 21H	;删除8个字符
     INT 21H	;删除8个字符

     MOV  BL,10
     MOV AH,0
     MOV AL,CH
     DIV BL
     ADD AH,30H
     ADD AL,30H
     MOV D1,AH
     MOV D2,AL
     MOV AH,2
     MOV DL,D2
     INT 21H
     MOV DL,D1
     INT 21H
     MOV DL,':'
     INT 21H	;输出小时（2个字符和一个冒号）

     MOV AH,0
     MOV AL,CL
     DIV BL
     ADD AH,30H
     ADD AL,30H
     MOV D1,AH
     MOV D2,AL
     MOV AH,2
     MOV DL,D2
     INT 21H
     MOV DL,D1
     INT 21H
     MOV DL,':'
     INT 21H	;输出分钟（2个字符和一个冒号）

     MOV AH,0
     MOV AL,DH
     DIV BL
     ADD AH,30H
     ADD AL,30H
     MOV D1,AH
     MOV D2,AL
     MOV AH,2
     MOV DL,D2
     INT 21H
     MOV DL,D1
     INT 21H	;输出秒数（2个字符）

     JMP BEGIN	; 循环显示
     
     MOV  AH,4CH
     INT  21H	;返回DOS
CODES  ENDS
END   START