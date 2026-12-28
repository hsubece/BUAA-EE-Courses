#include<stdio.h>
#include<string.h>
#include<stdlib.h>
#include<ctype.h>

typedef struct information
{
	char s[205];
	int op;
	double ans;
}Info;

//Info info[205];
int prior[150];//存放运算符的先后次序
Info stack[205]; int top=-1; 
char tmps[100],tmpsindex;
int c; double num;

void Init(void);
void Goop(int op);

int main()
{
	Init();
	while((c=getchar())!=EOF)
	{
		if(c=='\n') break;
		if(isdigit(c))
		{
			num=num*10+(double)(c-'0');
			tmps[tmpsindex++]=(char)c;
		}
		else
		{
			if(c==' ' && tmpsindex!=0)
			{
				strcpy(stack[++top].s,tmps);
				stack[top].ans=num;
				num=0; 
				memset(tmps,'\0',100); tmpsindex=0;
			}
			else
			{
				if(c==' ') continue;
				Goop(c);
			}
		}
	}
	for(int i=0;i<=top;i++)
	{
		printf("%s %d %.2lf\n",stack[i].s,stack[i].op,stack[i].ans);
	}
	return 0;
}

void Goop(int op)
{
	double temp;
	switch(op)
	{
		case '+':stack[top-1].ans=stack[top-1].ans+stack[top].ans;break;
		case '-':stack[top-1].ans=stack[top-1].ans-stack[top].ans;break;
		case '*':stack[top-1].ans=stack[top-1].ans*stack[top].ans;break;
		case '/':stack[top-1].ans=stack[top-1].ans/stack[top].ans;break;
	}
	
	int len1=strlen(stack[top-1].s);
	int len2=strlen(stack[top].s);
	if(prior[op]>stack[top-1].op)
	{
		strcat(stack[top-1].s,")");
		memmove(stack[top-1].s+1,stack[top-1].s,len1+1);
		stack[top-1].s[0]='(';
		len1+=2;
	}
	if(prior[op]>=stack[top].op)
	{
		strcat(stack[top].s,")");
		memmove(stack[top].s+1,stack[top].s,len2+1);
		stack[top].s[0]='(';
		len2+=2;
	}
	
	//两者接起来
	stack[top-1].s[len1++]=op;
	strcat(stack[top-1].s,stack[top].s);
	stack[top-1].op=prior[op];
	
	//后者清零
	memset(stack[top].s,'\0',205);
	stack[top].op=33;
	stack[top--].ans=-1;
}

void Init(void)
{
	prior['+']=prior['-']=1;
	prior['*']=prior['/']=2;
	for(int i=0;i<205;++i)
	{
		stack[i].ans=-1;
		stack[i].op=33;
		memset(stack[i].s,'\0',205);
	}
}