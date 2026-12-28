#include<stdio.h>
#include<stdlib.h>

typedef struct TREE
{
	int data;
	struct TREE *lchild,*rchild;
}*BTptr,BT;

int a[100],n;
BTptr root=NULL;

void BT_Insert(int data);
void DLRorder(BTptr Root);
void LDRorder(BTptr Root);
void LRDorder(BTptr Root);
void DLRorder2(BTptr Root);
void LDRorder2(BTptr Root);
void LRDorder2(BTptr Root);

int main()
{
	scanf("%d",&n);
	for(int i=0;i<n;i++)
	{
		scanf("%d",&a[i]);
		BT_Insert(a[i]);
	}
	
	DLRorder(root);
	puts("");
	DLRorder2(root);
	puts("");
	puts("");
	
	LDRorder(root);
	puts("");
	LDRorder2(root);
	puts("");
	puts("");
	
	LRDorder(root);
	puts("");
	LRDorder2(root);
	puts("");

	return 0;
}

void DLRorder2(BTptr Root)
{
	BTptr stack[n],p=Root;
	int top=-1;
	do
	{
		if(p!=NULL)
		{
			printf("%d ",p->data);
			stack[++top]=p;
			p=p->lchild;
		}
		else
		{
			p=stack[top--];
			p=p->rchild;
		}
	}while(p!=NULL || top!=-1);
}

void LDRorder2(BTptr Root)
{
	BTptr stack[n],p=Root;
	int top=-1;
	do
	{
		if(p!=NULL)
		{
			stack[++top]=p;
			p=p->lchild;
		}
		else
		{
			p=stack[top--];
			printf("%d ",p->data);
			p=p->rchild;
		}
	}while(p!=NULL || top!=-1);
}

//后序遍历的非递归算法
//需要记录上一次的结点  未完待续
void LRDorder2(BTptr Root)
{
	BTptr stack[n],p=Root;
	int top=-1;
	do
	{
		if(p!=NULL)
		{
			stack[++top]=p;
			p=p->lchild;
		}
		else
		{
			p=stack[top--];
			p=p->rchild;
		}
	}while(p!=NULL || top!=-1);
}

void DLRorder(BTptr Root)
{
	if(Root!=NULL)
	{
		printf("%d ",Root->data);
		DLRorder(Root->lchild);
		DLRorder(Root->rchild);
	}
}
void LDRorder(BTptr Root)
{
	if(Root!=NULL)
	{
		LDRorder(Root->lchild);
		printf("%d ",Root->data);
		LDRorder(Root->rchild);
	}
}
void LRDorder(BTptr Root)
{
	if(Root!=NULL)
	{
		LRDorder(Root->lchild);
		LRDorder(Root->rchild);
		printf("%d ",Root->data);
	}
}

void BT_Insert(int data)
{
	BTptr p,q;
	p=(BTptr)malloc(sizeof(BT));
	p->data=data; p->lchild=NULL; p->rchild=NULL;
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
			if(q->lchild==NULL)
			{
				q->lchild=p;
				break;
			}
			else q=q->lchild;
		}
		else if(q->data<data)
		{
			if(q->rchild==NULL)
			{
				q->rchild=p;
				break;
			}
			else q=q->rchild;
		}
		else
		{
			//do sth.
		}
	}
}