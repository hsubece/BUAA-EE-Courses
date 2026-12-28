; 定义数据段
DATAS  SEGMENT
     STRING  DB  'Hello World!(ID:22371196)',13,10,'$'
DATAS  ENDS
 
; 定义代码段
CODES  SEGMENT
     ASSUME    CS:CODES,DS:DATAS
     
START:
     MOV  AX,DATAS
     MOV  DS,AX
     
     LEA  DX,STRING	;获取字符串首地址
     
     MOV  AH,9
     INT  21H 	;输出字符串
               
     MOV  AH,4CH
     INT  21H	;返回DOS
CODES  ENDS
END   START