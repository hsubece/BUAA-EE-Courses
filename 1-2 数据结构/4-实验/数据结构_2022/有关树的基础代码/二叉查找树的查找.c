#include<stdio.h>
#include<stdlib.h>

typedef struct TREE
{
	int data;
	struct TREE *lchild,*rchild;
}*BTptr,BT;

BTptr root2=NULL;
int a[100],n;

void  BST_Insert2(int data);//非递归
BTptr BST_Search(int data,BTptr Root);
BTptr BST_Search_Recursion(int data,BTptr Root);

int main()
{
	scanf("%d",&n);
	for(int i=0;i<n;i++)
	{
		scanf("%d",&a[i]);
		BST_Insert2(a[i]);
	}
	return 0;
}

//BST基本功能——查找
//直接返回指向该数据的指针,若没有则返回NULL
BTptr BST_Search(int data,BTptr Root)
{
	BTptr p=Root;
	while(p!=NULL)
	{
		if(p->data>data)
			p=p->lchild;
		else if(p->data<data)
			p=p->rchild;
		else
			break;
	}
	return p;
}

BTptr BST_Search_Recursion(int data,BTptr Root)
{
	if(Root!=NULL)
	{
		if(Root->data==data)
			return Root;
		else if(Root->data>data)
			return BST_Search_Recursion(data,Root->lchild);
		else
			return BST_Search_Recursion(data,Root->rchild);
	}
	else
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
		else//如果这个数本来就存在
		{
			//do something else
		}
	}
}