#include<stdio.h>
#include<stdlib.h>

typedef struct BTREE
{
	int data;
	struct BTREE *lchild,*rchild;
}*BTptr,BT;

int a[100],n;

BTptr BST_Insert1(int data,BTptr Root);//递归
BTptr BST_Delete(int data,BTptr Root);
/*
二叉查找树删除的时候有四种情况
1) 若该节点为叶结点,直接删除即可
2) 若该节点只有左子树,则用左子树的根节点取代被删除结点
3) 若该节点只有右子树,则用右子树的根节点取代被删除结点
4) 若该节点既有左子树又有右子树,则用
   被删除节点的右子树中 值最小的结点/被删除节点的左子树中 值最大的结点
   取代被删除结点
*/

int main()
{
	BTptr root1=NULL;
	scanf("%d",&n);
	for(int i=0;i<n;i++)
	{
		scanf("%d",&a[i]);
		root1=BST_Insert1(a[i],root1);
	}
	
	root1=BST_Delete(2,root1);
	//输出检测
	while(root1!=NULL)
	{
		printf("%d ",root1->data);
		root1=root1->rchild;
	}
	return 0;
}

BTptr BST_Delete(int data,BTptr Root)
{
	BTptr p=Root,q=Head;//q是p的前驱
	BTptr max=p->lchild,fmax=p,min=p->rchild,fmin=p;//f-是前驱
	//如果树是空的,那么返回NULL
	if(Root==NULL)	return NULL;
	while(p!=NULL)
	{
		if(p->data>data)
		{
			q=p;
			p=p->lchild;
		}
		else if(p->data<data)
		{
			q=p;
			p=p->rchild;
		}
		else
		{
			break;
		}
	}
	//如果没找到这个数据,那么返回根结点
	if(p==NULL) return Root;
	//情况1
	if(p->lchild==NULL && p->rchild==NULL)
	{
		//如果p是Root,那么直接返回NULL
		if(p==Root) 
		{
			free(p);
			return NULL;
		}
		
		if(q->data>data) q->lchild=NULL;
		else q->rchild=NULL;
		//free(p);
	}
	//情况4 以下说明中前面表示在左子树中找max
	else if(p->lchild!=NULL && p->rchild!=NULL)
	{
		
		//两个循环分别找左子树中的max与右子树中的min
		while(max->rchild!=NULL)
		{
			fmax=max;
			max=max->rchild;
		}
		while(min->lchild!=NULL)
		{
			fmin=min;
			min=min->lchild;
		}
		//还要考虑该结点有无左子树/右子树
		//考虑之后发现代码都是一样的
		//这是左子树中找max
		fmax->rchild=max->lchild;
		max->lchild=p->lchild;
		max->rchild=p->rchild;
		if(q->data>data) q->lchild=max;
		else q->rchild=max;
		//这是右子树中找min
		fmin->lchild=min->rchild;
		min->lchild=p->lchild;
		min->rchild=p->rchild;
		if(q->data>data) q->lchild=min;
		else q->rchild=min;
		
		//free(p);
	}
	//情况2,3
	else
	{
		//如果结点无左子树
		if(p->lchild==NULL)
		{
			//如果p是Root,那么把Root移到下一个位置
			if(p==Root)
			{
				Root=p->rchild;
				free(p);
			}
			
			if(q->data>data) q->lchild=p->rchild;
			else q->rchild=rchild;
		}
		//如果结点无右子树
		else
		{
			//如果p是Root,那么把Root移到下一个位置
			if(p==Root)
			{
				Root=p->lchild;
				free(p);
			}
			
			if(q->data>data) q->lchild=p->lchild;
			else q->rchild=p->lchild;
		}
		//free(p);
	}
}

//递归建立
BTptr BST_Insert1(int data,BTptr Root)
{
	if(Root==NULL)
	{
		Root=(BTptr)malloc(sizeof(BT));
		Root->data=data;
		Root->lchild=NULL; Root->rchild=NULL;
	}
	else if(Root->data>data)
	{
		Root->lchild=BST_Insert1(data,Root->lchild);
	}
	else if(Root->data<data)
	{
		Root->rchild=BST_Insert1(data,Root->rchild);
	}
	else//如果这个数据本来就有
	{
		//dosomething
	}
	return Root;
}