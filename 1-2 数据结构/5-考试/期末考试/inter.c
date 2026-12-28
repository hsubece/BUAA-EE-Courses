#include<stdio.h>
#include<string.h>
#include<stdlib.h>
#include<ctype.h>

typedef struct INFO
{
	double num;
	char name;
}Info;

typedef struct TREE
{
	double num;
	char op;
	int flag;
	struct TREE *lchild,*rchild;
}*BTptr,BT;

Info var[1000]; int varindex=-1;//存储变量
char s[2700];

char prior[48];
BTptr root=NULL;
BTptr op[1500],number[1500];
int topop=0,topnum=0;//从1开始存

void Init(void);
double Calculate(char *str);
void BT_op(void);
void BT_stack(double data,char OP);
int find_value(char name);//根据变量的名字找变量的值
void LRDorder(BTptr Root);//遍历计算
double Goop(BTptr Root);//计算值

int main()
{
	Init();
	while(1)
	{
		scanf("%s",s);
		if(strcmp(s,"exit")==0)//这里要不要加等于还待定
			break;
		else if(strcmp(s,"print")==0)
		{
			int c;
			double tmp[100];
			int tmpindex=0;
			while(1)
			{
				c=getchar();
				if(!isalpha(c)&&c!=' ') //到末尾就退出循环
				{ 
					int i;
					for(i=0;i<tmpindex-1;i++)
						printf("%.3lf ",tmp[i]);
					printf("%.3lf",tmp[i]);
					printf("\n"); break; 
				}
				if(isalpha(c))
				{
					//printf("%c ",c);
					tmp[tmpindex++]=var[find_value((char)c)].num;
				}
			}
		}
		else//下面就是赋值运算
		{
			char *ss=s;
			int temp=(int)find_value(ss[0]);
			//printf("%d\n",temp);
			if(temp>varindex)
			{
				var[++varindex].name=ss[0];//变量名存储成功
				ss+=2;//从ss开始就是表达式
				var[varindex].num=Calculate(ss);
				free(root); root=NULL;
			}
			else
			{
				//puts("555");
				ss+=2;//从ss开始就是表达式
				var[temp].num=Calculate(ss);
				free(root); root=NULL;
			}
		}
		memset(s,'\0',2700);
	}
	//for(int i=0;i<=varindex;i++)
		//printf("%c %.3lf\n",var[i].name,var[i].num);
	return 0;
}

double Calculate(char *str)
{
	int len=strlen(str);
	*(str+len)='='; len++;
	//printf("%s %d\n",str,len);
	for(int i=0;i<len;i++)
	{
		static int num=0;
		if(isdigit(str[i]))
			num=num*10+str[i]-'0';
		else
		{
			if(str[i]=='\n' || str[i]=='\r')
				break;
			printf("%d\n",num);
			//要注意这个地方,如果两个符号连在一起,那么num=0,不用入栈
			if(num) 
			{
				BT_stack((double)num,0);
				num=0;
			}
			//如果是变量,直接找到这个变量对应的值,入number栈
			if(isalpha(str[i]))
			{
				double tmp=var[find_value(str[i])].num;
				//printf("%.3lf\n",tmp);
				BT_stack(tmp,0);
				continue;
			}
			
			//如果是右括号,那么一直建立树,直到左括号
			if(str[i]==')')
			{
				while(op[topop]->op!='(')
					BT_op();
				free(op[topop--]);
			}
			//如果是等号,那么一直建立树,直到结束
			else if(str[i]=='=')
			{
				//puts("666");
				while(topnum>1)
					BT_op();
			}
			//如果是运算符且优先级比前面的小,则运算一次再存入
			else if(prior[op[topop]->op]>=prior[str[i]] && str[i]!='(')
			{
				BT_op();
				BT_stack(0,str[i]);
			}
			//左括号直接存入,优先级比前面大的也直接存入
			else
			{
				BT_stack(0,str[i]);
			}
			printf("%d %d\n",topop,topnum);	
		}
	}
	LRDorder(root);
	if(root==NULL) root=number[topnum];
	//printf("%.3lf\n",root->num);
	topnum=topop=0; 
	return root->num;
}
	

//计算值
double Goop(BTptr Root)
{
	double ans;
	switch(Root->op)
	{
		case '+': ans=Root->lchild->num+Root->rchild->num;break;
		case '-': ans=Root->lchild->num-Root->rchild->num;break;
		case '*': ans=Root->lchild->num*Root->rchild->num;break;
		case '/': ans=Root->lchild->num/Root->rchild->num;break;
	}
	return ans;
}

//遍历计算
void LRDorder(BTptr Root)
{
	if(Root!=NULL)
	{
		LRDorder(Root->lchild);
		LRDorder(Root->rchild);
		if(Root->lchild!=NULL && Root->rchild!=NULL && Root->lchild->flag==1 && Root->rchild->flag==1)
		{
			Root->num=Goop(Root);
			Root->flag=1; Root->op=0;
			free(Root->lchild); Root->lchild=NULL;
			free(Root->rchild); Root->rchild=NULL;
		}
	}
}

//根据变量的名字找到它的值
int find_value(char name)
{
	int i;
	for(i=0;i<=varindex;i++)
	{
		if(name==var[i].name)
			return i;
	}
	return i;
}

//入栈
void BT_stack(double data,char OP)
{
	//OP=0表示是数
	if(OP==0)
	{
		//puts("6666");
		number[++topnum]=(BTptr)malloc(sizeof(BT));
		number[topnum]->flag=1;
		number[topnum]->num=data;
		number[topnum]->op=0;
		number[topnum]->lchild=NULL;
		number[topnum]->rchild=NULL;
	}
	//OP!=0表示是运算符
	else
	{
		op[++topop]=(BTptr)malloc(sizeof(BT));
		op[topop]->flag=0;
		op[topop]->num=0;
		op[topop]->op=OP;
		op[topop]->lchild=NULL;
		op[topop]->rchild=NULL;
	}
}

//建立树
void BT_op(void)
{
	op[topop]->rchild=number[topnum--]; 
	op[topop]->lchild=number[topnum--]; 
	root=op[topop--]; 
	number[++topnum]=root;
}

void Init(void)
{
	op[topop]=(BTptr)malloc(sizeof(BT));
	op[topop]->op=0;
	op[topop]->flag=0;
	op[topop]->num=0;
	
	
	prior['+']=prior['-']=2;
	prior['*']=prior['/']=3;
	prior['(']=prior[')']=1;
}