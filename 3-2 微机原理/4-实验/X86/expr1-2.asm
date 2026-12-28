; 定义数据段
DATAS  SEGMENT
     STR1 DB  'Hello World!(ID:22371196)',13,10,'$'
     STR2 DB  'Hello Beihang!(ID:22371196)',13,10,'$'
DATAS  ENDS
 
; 定义代码段
CODES  SEGMENT
     ASSUME    CS:CODES,DS:DATAS
     
START:
     MOV  AX,DATAS
     MOV  DS,AX

     MOV  AH,7
     INT 21H
     
     LEA  DX,STR1	;获取字符串首地址
     CMP AL,'1'
     JZ PRINT
     LEA  DX,STR2	;获取另一个字符串首地址
     
PRINT:     MOV  AH,9
     INT  21H 	;输出字符串
               
     MOV  AH,4CH
     INT  21H	;返回DOS
CODES  ENDS
END   START