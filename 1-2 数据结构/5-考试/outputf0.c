#include <stdio.h>
#include <ctype.h>
#include <string.h>

char format[23],s[105];
int m,n,flag;//flag=1表示右对齐

void getmn(void);
int min(int x,int y)
{
	return (x>y?y:x);
}

int main()
{
	gets(format);
	gets(s);
	
	getmn();
	int length=strlen(s);
	m=min(m,length);
	
	int i,j;
	if(n<=length)
	{
		if(flag==1)
		{
			for(i=1;i<=length-m;i++)
			{
				printf(" ");
			}
			for(i=0;i<m;i++)
			{
				printf("%c",s[i]);
			}
		}
		else
		{
			for(i=0;i<m;i++)
			{
				printf("%c",s[i]);
			}
			for(i=1;i<=length-m;i++)
			{
				printf(" ");
			}
		}
	}
	else
	{
		if(flag==0)
		{
			for(i=0;i<m;i++)
			{
				printf("%c",s[i]);
			}
			for(i=1;i<=n-m;i++)
			{
				printf("#");
			}
		}
		else
		{
			for(i=1;i<=n-m;i++)
			{
				printf("#");
			}
			for(i=0;i<m;i++)
			{
				printf("%c",s[i]);
			}
		}
	}
	
	return 0;
}

void getmn(void)
{
	flag=(format[1]=='-');
	
	int i;
	for(i=!isdigit(format[1])+1;format[i]!=':';i++)
	{
		m=m*10+format[i]-'0';
	}
	for(i+=1;format[i]!='S';i++)
	{
		n=n*10+format[i]-'0';
	}
}