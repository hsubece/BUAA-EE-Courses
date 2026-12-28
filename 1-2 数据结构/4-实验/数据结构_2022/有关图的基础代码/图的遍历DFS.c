#include<stdio.h>
#include<stdlib.h>

#define VMax 1000

typedef struct edge
{
	int adjvex;
	int weight;
	struct edge *next;
}ELink;
typedef struct ver
{
	int vertex;
	ELink *link;
}VLink;

int n,visited[VMax+1];
VLink G[VMax+1];

void Create_Graph(VLink *graph,int n);
ELink *Insert_Graph(ELink *head,int aver,int weight);
void DFS_Travel(VLink *graph,int n);
void DFS(VLink *graph,int i);

int main()
{
	scanf("%d",&n);
	Create_Graph(G,n);
	
	DFS_Travel(G,n);
}

void DFS_Travel(VLink *graph,int n)
{
	for(int i=1;i<=n;i++)
		if(visited[i]==0)
			DFS(graph,i);
}

void DFS(VLink *graph,int i)
{
	printf("%d ",graph[i].vertex);
	visited[i]=1;
	for(ELink *p=graph[i].link;p!=NULL;p=p->next)
	{
		if(!visited[p->adjvex])
			DFS(graph,p->adjvex);
	}
}

void Create_Graph(VLink *graph,int n)
{
	int v1,v2,i;
	for(i=1;i<=n;i++)
	{
		scanf("%d%d",&v1,&v2);
		graph[v1].vertex=v1;
		while(v2!=-1)
		{
			graph[v1].link=Insert_Graph(graph[v1].link,v2,1);
			//graph[v2].link=Insert_Graph(graph[v2].link,v1,1);
			scanf("%d",&v2);
		}
	}	
}

ELink *Insert_Graph(ELink *head,int aver,int weight)
{
	ELink *e,*p=head;
	e=(ELink*)malloc(sizeof(ELink));
	e->weight=weight; e->adjvex=aver; e->next=NULL;
	
	if(head==NULL)
		return e;
	while(p->next!=NULL)
		p=p->next;
	p->next=e;
	return head;
}