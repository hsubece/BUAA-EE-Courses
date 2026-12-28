#include<stdio.h>
#include<stdlib.h>

typedef struct edge
{
	int adjvex;
	int weight;
	struct edge *next;
}*ELinkptr,ELink;

typedef struct ver
{
	int vertex;//顶点信息
	ELinkptr link;
}*VLinkptr,VLink;

ELinkptr Insert_Edge(ELinkptr head,int avex,int weight);

int main()
{
	int n,v1,v2;
	scanf("%d",&n);
	VLink G[n];
	for(int i=0;i<n;i++)
		G[i].link=NULL;
	
	for(int i=0;i<n;i++)
	{
		scanf("%d%d",&v1,&v2);
		while(v2!=-1)
		{
			G[v1].link=Insert_Edge(G[v1].link,v2,1);
			G[v2].link=Insert_Edge(G[v2].link,v1,1);
			scanf("%d",&v2);
		}
	}
	return 0;
}

ELinkptr Insert_Edge(ELinkptr head,int avex,int weight)
{
	ELinkptr e,p=head;
	e=(ELinkptr)malloc(sizeof(ELink));
	e->next=NULL; e->adjvex=avex; e->weight=weight;
	
	if(head==NULL)
		return e;
	
	while(p->next!=NULL)
		p=p->next;
	p->next=e;
	return head;
}