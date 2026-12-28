#include<stdio.h>
#include<stdlib.h>

typedef struct BTREE
{
	int data;
	int time;
	struct BTREE *lchild,*rchild;
}*BTptr,BT;

int a[100],n,ans;//ans记录总比较次数
int timemax=1;//记录出现的最大次数
BTptr root=NULL;
BT tmp[100]; int tmpindex;//存放后序遍历的元素
int stack[100],top=-1;

void  BST_Insert(int data);
void LRDorder(BTptr Root);
void preorder(BTptr root,int data);

int main()
{
	scanf("%d",&n);
	for(int i=0;i<n;i++)
	{
		scanf("%d",&a[i]);
		BST_Insert(a[i]);
	}
	printf("%d\n",ans);
	LRDorder(root);
	
	int data;//得到要找它的序列的那个值
	for(int i=0;i<tmpindex;i++)
	{
		if(tmp[i].time==timemax)
		{
			data=tmp[i].data;
			break;
		}
	}
	
	preorder(root,data);
	return 0;
}

void preorder(BTptr root,int data)
{
	if(root!=NULL)
	{
		stack[++top]=root->data;
		if(data==root->data)
		{
			for(int i=0;i<=top;++i)
				printf("%d ",stack[i]);
			return ;
		}
		preorder(root->lchild,data);
		preorder(root->rchild,data);
		stack[top--]=0;
	}
}

void LRDorder(BTptr Root)
{
	if(Root!=NULL)
	{
		LRDorder(Root->lchild);
		LRDorder(Root->rchild);
		//printf("%d %d\n",Root->data,Root->time);
		tmp[tmpindex].data=Root->data;
		tmp[tmpindex++].time=Root->time;
	}
}

void  BST_Insert(int data)
{
	BTptr p,q;//q是前驱结点
	p=(BTptr)malloc(sizeof(BT));
	p->data=data; p->time=1;
	p->lchild=NULL; p->rchild=NULL;
	
	if(root==NULL)
	{
		root=p;
		return ;
	}
	
	q=root;
	while(1)
	{
		if(q->data>data)
		{
			ans++;
			if(q->lchild==NULL)
			{
				q->lchild=p;
				break;
			}
			else q=q->lchild;
		}
		else if(q->data<data)
		{
			ans++;
			if(q->rchild==NULL)
			{
				q->rchild=p;
				break;
			}
			else q=q->rchild;
		}
		else//如果这个数本来就存在
		{
			ans++;
			q->time++;
			if(q->time>timemax)
				timemax=q->time;
			break;
		}
	}
}