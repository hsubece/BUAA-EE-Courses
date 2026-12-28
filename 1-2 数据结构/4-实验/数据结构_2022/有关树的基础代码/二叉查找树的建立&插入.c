#include<stdio.h>
#include<stdlib.h>

typedef struct BTREE
{
	int data;
	struct BTREE *lchild,*rchild;
}*BTptr,BT;

int a[100],n;
BTptr root2=NULL;
int h,fh=1;
int hh,fhh=1;

BTptr BST_Insert1(int data,BTptr Root);//递归
void  BST_Insert2(int data);//非递归

int main()
{
	BTptr root1=NULL;
	
	scanf("%d",&n);
	for(int i=0;i<n;i++)
	{
		scanf("%d",&a[i]);
	}
	
	for(int i=0;i<n;i++)
	{
		root1=BST_Insert1(a[i],root1);
		BST_Insert2(a[i]);
	}
	
	//输出检测
	while(root1!=NULL)
	{
		printf("%d %d\n",root1->data,root2->data);
		root1=root1->rchild;
		root2=root2->rchild;
	}
	printf("%d %d",h,hh);
	return 0;
}

//递归建立
BTptr BST_Insert1(int data,BTptr Root)
{
	if(Root==NULL)
	{
		Root=(BTptr)malloc(sizeof(BT));
		Root->data=data;
		Root->lchild=NULL; Root->rchild=NULL;
		if(fh>h) h=fh;
		fh=1;
	}
	else if(Root->data>data)
	{
		fh++;
		Root->lchild=BST_Insert1(data,Root->lchild);
	}
	else if(Root->data<data)
	{
		fh++;
		Root->rchild=BST_Insert1(data,Root->rchild);
	}
	else//如果这个数据本来就有
	{
		//dosomething
	}
	return Root;
}

//非递归建立
void BST_Insert2(int data)
{
	BTptr p,q;//q是前驱结点
	p=(BTptr)malloc(sizeof(BT));
	p->data=data;
	p->lchild=NULL; p->rchild=NULL;
	
	if(root2==NULL)
	{
		root2=p;
		return ;
	}
	
	q=root2;
	while(1)
	{
		if(q->data>data)
		{
			fhh++;
			if(q->lchild==NULL)
			{
				q->lchild=p;
				break;
			}
			else q=q->lchild;
		}
		else if(q->data<data)
		{
			fhh++;
			if(q->rchild==NULL)
			{
				q->rchild=p;
				break;
			}
			else q=q->rchild;
		}
		else//如果这个数本来就存在
		{
			//do something else
		}
	}
	if(fhh>hh) hh=fhh;
	fhh=1;
}