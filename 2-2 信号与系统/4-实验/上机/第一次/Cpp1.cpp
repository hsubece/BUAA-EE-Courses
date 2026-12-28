#include<iostream>
#include<math.h>
#include<string.h>
#include<fstream>

using namespace std;

float dt=0.1;
float bd;

ofstream fout("data.out");

void init()
{
	cout<<"enter the left bound and right bound"<<endl;
	cin>>bd;
}

float fu(float t)
{
	if(t>=0) return 1;
	else  return 0;
}

float f1(float t)
{
	return (fu(t+2)-fu(t-2));
}

float f2(float t)
{
	float r;
	r=t*(fu(t)-fu(t-2))+(4-t)*(fu(t-2)-fu(t-4));
	return r;
}

void sim()
{
	float t1,t2,i,j,k,r1,r2,rsum;

	t2=0;
	while(t2<=bd+dt)
	{
		//cout<<t2<<endl;system("pause");
		t1=0;
		rsum=0;
		while(t1<=t2)
		{
			r1=f1(t1);
			r2=f2(t2-t1);
			rsum+=(r1*r2*dt);
			t1=t1+dt;
			//cout<<dt<<endl;system("pause");
		}
		fout<<t2<<" "<<rsum<<endl;
		t2+=dt;
	}
}

int main()
{
	init();
	sim();

	return 0;
}
