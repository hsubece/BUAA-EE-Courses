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
	int vertex;
	ELinkptr link;
}*VLinkptr,VLink;

void Create_Graph(VLinkptr graph,int n);
ELinkptr Insert_Edge(ELinkptr head,int aver,int weight);
void BFS_Travel(VLinkptr graph,int *visited);
void BFS(VLinkptr graph,int i,int *visited);

int n;

int main()
{
	scanf("%d",&n);
	VLink G[n+1];
	for(int i=0;i<=n;i++)
		G[i].link=NULL;
	int *visited=(int*)calloc(n+1,sizeof(int));
	
	Create_Graph(G,n);
	
	BFS_Travel(G,visited);
	
	return 0;
}

void BFS_Travel(VLinkptr graph,int *visited)
{
	for(int i=1;i<=n;i++)
		if(visited[i]==0)
			BFS(graph,i,visited);
}

void BFS(VLinkptr graph,int i,int *visited)
{
	ELinkptr p;
	int *tmp=(int*)calloc(n,sizeof(int));
	int front=0,rear=-1;
	printf("%d ",graph[i].vertex);
	visited[i]=1;
	tmp[++rear]=graph[i].vertex;
	
	while(rear>=front)
	{
		i=tmp[front++];
		p=graph[i].link;
		for(;p!=NULL;p=p->next)
		{
			if(visited[p->adjvex]==0)
			{
				printf("%d ",graph[p->adjvex].vertex);
				visited[p->adjvex]=1;
				tmp[++rear]=p->adjvex;
			}
		}
	}
}

void Create_Graph(VLinkptr graph,int n)
{
	int i,v1,v2;
	for(i=1;i<=n;i++)
	{
		scanf("%d%d",&v1,&v2);
		graph[v1].vertex=v1;
		while(v2!=-1)
		{
			graph[v1].link=Insert_Edge(graph[v1].link,v2,1);
			graph[v2].link=Insert_Edge(graph[v2].link,v1,1);
			scanf("%d",&v2);
		}
	}
}

ELinkptr Insert_Edge(ELinkptr head,int aver,int weight)
{
	ELinkptr p=head,e;
	e=(ELinkptr)malloc(sizeof(ELink));
	e->adjvex=aver; e->weight=weight; e->next=NULL;
	
	if(head==NULL)
		return e;
	
	while(p->next!=NULL)
		p=p->next;
	p->next=e;
	return head;
}