#include<stdio.h>
#include<stdlib.h>

typedef struct PRODUCT
{
	int price;
	struct PRODUCT *link;
}*Productptr,Product;

void Insert_After_n(Productptr list, int n, int data);

int main()
{
	
	return 0;
}

void Insert_After_n(Productptr list, int n, int data)
{
	Productptr q,p=list;
	int i;
	
	for(i=1;p->link!=NULL&&i<n;p=p->link,i++)
		;
	q=(Productptr)malloc(sizeof(Product));
	q->price=data;
	q->link=p->link;
	p->link=q;
}