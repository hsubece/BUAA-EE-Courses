#include<stdio.h>
#include<stdlib.h>

#define VMAX 100

typedef struct edge
{
	int eno;
	int weight;
	int adjvex;
	struct edge *next;
}ELink;
typedef struct ver
{
	int vertex;
	ELink *link;
}VLink;

void Create_Graph(VLink *graph,int n);
ELink *Insert_Graph(ELink *head,int aver,int eno,int weight);

VLink G[VMAX];
int EN,VN;

int main()
{
	scanf("%d%d",&VN,&EN);
	Create_Graph(G,EN);
	
	return 0;
}

void Create_Graph(VLink *graph,int n)
{
	int v1,v2,weight,eno;
	for(int i=1;i<=n;i++)
	{
		scanf("%d%d%d%d",&eno,&v1,&v2,&wegiht);
		graph[v1].link=Insert_Graph(graph[v1].link,v2,eno,weight);
	}
}

ELink *Insert_Graph(ELink *head,int aver,int eno,int weight)
{
	ELink *e,*p=head;
	e=(ELink*)malloc(sizeof(ELink));
	e->eno=eno; e->weight=weight; e->adjvex=aver; e->next=NULL;
	
	if(head==NULL)
		return e;
	while(p->next!=NULL)
		p=p->next;
	p->next=e;
	return head;
}