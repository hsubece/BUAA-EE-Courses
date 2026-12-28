#include<stdio.h>
#include<stdlib.h>

typedef struct TREE
{
	int data;
	struct TREE *lchild,*rchild;
}*BTptr,BT;

int a[100],n;
BTptr root2;

void BST_Insert2(int data);
BTptr BST_Insert1(int data,BTptr Root);

int main()
{
	BTptr root1=NULL;
	
	scanf("%d",&n);
	for(int i=0;i<n;i++)
	{
		scanf("%d",&a[i]);
		BST_Insert2(a[i]);
		root1=BST_Insert1(a[i],root1);
	}
	
	while(root2!=NULL)
	{
		printf("%d %d\n",root1->data,root2->data);
		root1=root1->rchild;
		root2=root2->rchild;
	}
	return 0;
}

void BST_Insert2(int data)
{
	BTptr p,q;
	p=(BTptr)malloc(sizeof(BT));
	p->data=data; p->lchild=NULL; p->rchild=NULL;
	
	if(root2==NULL)
	{
		root2=p;
		return;
	}
	
	q=root2;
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
		else//data本来就在原来树中
		{
			// do something
		}
	}
}
BTptr BST_Insert1(int data,BTptr Root)
{
	BTptr p,q;
	if(Root==NULL)
	{
		Root=(BTptr)malloc(sizeof(BT));
		Root->data=data;
		Root->lchild=NULL; Root->rchild=NULL;
	}
	else
	{
		if(Root->data>data)
		{
			Root->lchild=BST_Insert1(data,Root->lchild);
		}
		else if(Root->data<data)
		{
			Root->rchild=BST_Insert1(data,Root->rchild);
		}
		else
		{
			//do sth.
		}
	}
	return Root;
}