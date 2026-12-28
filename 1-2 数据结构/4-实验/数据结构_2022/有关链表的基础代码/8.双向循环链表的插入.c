/*
**在数据x的后面插入链表
*/
#include<stdio.h>
#include<stdlib.h>

typedef struct PRODUCT
{
	int price;
	struct PRODUCT *llink;
	struct PRODUCT *rlink;
}*Productptr,Product;

/*
**成功返回1,不成功返回0
*/
int Insert_Afterx(Productptr *list,int x);

int main()
{
	
	return 0;
}

int Insert_Afterx(Productptr *list,int x)
{
	Productptr p=list,q;
	int n=0;
	/*
	for(q=list;q->price!=x;q=q->rlink)
	{
		if(q==p) n++;
		if(n>=2) return 0;
	}
	*/
	
	for(q=list;q!=list&&q->data!=x;q=q->rlink)/*寻找满足条件的链结点*/
	{
		if(q==list)
			return-1;/*没有找到满足条件的结点*/
	}

	
	p=(Productptr)malloc(sizeof(Product));
	p->price=data;
	
	p->llink=q; p->rlink=q->rlink;
	q->rlink->llink=p; q->rlink=p;
}