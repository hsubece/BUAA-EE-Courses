/*
**删除数据为x的链结点
*/

#include <stdio.h>
#include <stdlib.h>

typedef struct PRODUCT
{
	int price;
	struct PRODUCT *llink;
	struct PRODUCT *rlink;
}*Productptr,Product;

//请务必保证此链表中有x这个数据
Productptr Delete_x_ptr(Productptr list,int x);

int main()
{
	
	return 0;
}

Productptr Delete_x_ptr(Productptr list,int x)
{
	Productptr p,q;
	
	for(q=list;q->price!=x;q=q->rlink)
		;
	if(q==list)
	{
		q->llink->rlink=q->rlink;
		q->rlink->llink=q->llink;
		list=q->rlink;
	}
	else
	{
		q->llink->rlink=q->rlink;
		q->rlink->llink=q->llink;
	}
	free(q);//释放空间
	
	return list;
}