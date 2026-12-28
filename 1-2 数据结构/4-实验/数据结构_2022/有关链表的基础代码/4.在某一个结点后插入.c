#include<stdio.h>
#include<stdlib.h>

typedef struct PRODUCT
{
	int price;
	struct PRODUCT *link;
}*Productptr,Product;

void Insert_Link(Productptr p,int data);

int main()
{
	
	return 0;
}

void Insert_Link(Productptr p,int data)
{
	Productptr q;
	q=(Productptr)malloc(sizeof(Product));
	q->price=data;
	q->link=p->link;
	p->link=q;
}