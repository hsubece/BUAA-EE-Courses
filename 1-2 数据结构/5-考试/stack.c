#include<stdio.h>
#include<string.h>
#include<stdlib.h>

typedef struct FUNCTION
{
	char name[23];
	struct FUNCTION *itsfunc[12];//从1开始
	int funcindex;
}Func;

Func function[101];//从1开始
int order;
char stack[105][23];//从1开始
int top;
int queue[101];//方便查找

char s[23]; int op;

void Scan(void);
void Print(void);
void Doop(int op);

int main()
{
	Scan();
	while(top!=0)
	{
		scanf("%d",&op);
		Doop(op);
	}
	Print();
	return 0;
}

void Scan(void)
{
	scanf("%d %s",&op,s);
	
	strcpy(function[++order].name,s);
	function[order].funcindex=0;
	
	strcpy(stack[++top],s);
	
	queue[top]=order;
}

void Print(void)
{
	for(int i=1;i<=order;i++)
	{
		if(function[i].funcindex==0)
		{
			continue;
		}
		else
		{
			printf("%s:",function[i].name);
			int j;
			for(j=1;j<function[i].funcindex;j++)
			{
				printf("%s,",function[i].itsfunc[j]->name);
			}
			printf("%s\n",function[i].itsfunc[j]->name);
		}
	}
}

void Doop(int op)
{
	//op不为0开始操作
	if(op)
	{
		scanf("%s",s);
		int i;//先看有没有存过
		for(i=1;i<=order;i++)
			if(strcmp(s,function[i].name)==0)
				break;
		
		if(i>order)//之前没存过
		{
			strcpy(function[++order].name,s);
			function[order].funcindex=0;
			function[queue[top]].itsfunc[++function[queue[top]].funcindex]=&function[order];
			strcpy(stack[++top],s);
			queue[top]=order;
		}
		else//之前存过
		{
			int k;//还要看函数调用关系有没有存过
			for(k=1;k<=function[queue[top]].funcindex;k++)
				if(strcmp(s,function[queue[top]].itsfunc[k]->name)==0)
					break;
				
			//函数调用关系没存过,存过就直接入栈
			if(k>function[queue[top]].funcindex)
				function[queue[top]].itsfunc[++function[queue[top]].funcindex]=&function[i];
				
			strcpy(stack[++top],s);
			queue[top]=i;
		}
	}
	else
	{
		memset(stack[top--],'\0',23);
	}
}