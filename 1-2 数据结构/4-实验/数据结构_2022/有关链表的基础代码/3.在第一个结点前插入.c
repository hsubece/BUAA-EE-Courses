#include<stdio.h>
#include<stdlib.h>

typedef struct PRODUCT
{
	int price;
	struct PRODUCT *link;
}*Productptr,Product;

Productptr Insert_First(Productptr list, int data);

int main()
{
	
	return 0;
}

Productptr Insert_First(Productptr list, int data)
{
	Productptr p;
	p=(Productptr)malloc(sizeof(Product));
	p->price=data;
	p->link=list;
	
	return list;
}