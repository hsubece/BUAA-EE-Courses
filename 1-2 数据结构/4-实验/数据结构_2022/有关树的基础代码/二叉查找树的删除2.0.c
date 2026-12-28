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
BTptr BST_Delete(int data,BTptr Root);
BTptr BST_Search(int data,BTptr Root);

int main()
{
	scanf("%d",&n);
	for(int i=0;i<n;i++)
	{
		scanf("%d",&a[i]);
		BST_Insert2(a[i]);
	}
	

	root2=BST_Delete(a[2],root2);
	root2=BST_Delete(a[4],root2);
	root2=BST_Delete(a[5],root2);
	printf("%d ",BST_Search(a[2],root2)==NULL);
	printf("%d ",BST_Search(a[4],root2)==NULL);
	printf("%d ",BST_Search(a[7],root2)==NULL);
	printf("%d\n",BST_Search(a[5],root2)==NULL);
	root2=root2->lchild;
	while(root2!=NULL)
	{
		printf("%d ",root2->data);
		root2=root2->rchild;
	}
	return 0;
}

//BST基本功能——查找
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

//最后只返回根节点,而不返回是否查找成功
BTptr BST_Delete(int data,BTptr Root)
{
	BTptr p=Root,q=NULL;//q是p的前驱
	//如果树是空的,那么返回NULL
	if(Root==NULL)	return NULL;
	//寻找data数据中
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
		free(p);
	}
	//情况4 以下说明中 在前面的表示在左子树中找max
	else if(p->lchild!=NULL && p->rchild!=NULL)
	{
		BTptr max=p->lchild,fmax=p,min=p->rchild,fmin=p;//f-是前驱
		//找左子树中的max
		while(max->rchild!=NULL)
		{
			fmax=max;
			max=max->rchild;
		}
		/*找右子树中的min
		while(min->lchild!=NULL)
		{
			fmin=min;
			min=min->lchild;
		}
		*/
		
		/*！！！！！
		**以前的思路是用找到的max/min结点替换掉p
		**但这样做十分麻烦,所以可以考虑交换数据,然后删掉max/min
		
		//还要考虑max/min结点有无左子树/右子树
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
		else q->rchild=min;*/
		
		//这样做可以让两种方式都适用
		int tmp=p->data;
		p->data=max->data;
		max->data=tmp;
		BST_Delete(max->data,fmax);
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
				return Root;
			}
			
			if(q->data>data) q->lchild=p->rchild;
			else q->rchild=p->rchild;
			free(p);
		}
		//如果结点无右子树
		else
		{
			//如果p是Root,那么把Root移到下一个位置
			if(p==Root)
			{
				Root=p->lchild;
				free(p);
				return Root;
			}
			
			if(q->data>data) q->lchild=p->lchild;
			else q->rchild=p->lchild;
			free(p);
		}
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