; 定义数据段
DATAS  SEGMENT
     LAST DB 70
     D1    DB ?
     D2    DB ?
DATAS  ENDS
 
CODE2 SEGMENT
ASSUME    CS:CODE2,DS:DATAS
; 新的中断服务程序  
NewProc PROC FAR  
     PUSH AX
     PUSH BX
     PUSH CX
     PUSH DX
     STI

     ; 在这里添加你自己的代码  
     ; ...  

     MOV AH,03H
     MOV BX,0
     INT 10H	;AX为当前光标位置
     PUSH DX	;保存旧光标位置

     MOV AH,2CH
     INT 21H	;读取当前时间
     CMP DH,LAST
     JZ EXIT	;没有变化，重新读取当前时间
     MOV LAST,DH	;如果有变化，更新当前时间

     MOV AH,02H
     MOV DH,0
     MOV DL,48H
     INT 10H	;设置DX到新光标位置

     MOV BL,10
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
     MOV AL,LAST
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
  
EXIT:	POP DX
     MOV AH,02H
     INT 10H;设置DX到原光标位置

     POP DX
     POP CX
     POP BX
     POP AX
     IRET		; 恢复现场，返回中断  
NewProc ENDP
CODE2 ENDS

; 定义代码段
CODES  SEGMENT
     ASSUME    CS:CODES,DS:DATAS
     
START:
     MOV AX,DATAS
     MOV DS,AX

; 保存旧的中断向量  
     CLI				; 关闭中断  
     MOV DX,OFFSET NewProc
     MOV AX,SEG NewProc
     MOV DS,AX			;设置新的中断向量 DS:DX
     MOV AL,1CH
     MOV AH,25H
     INT 21H

     STI
     MOV AH,4CH
     INT 21H	;返回DOS
CODES  ENDS
END   START