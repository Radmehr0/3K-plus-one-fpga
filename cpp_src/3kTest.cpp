#include <iostream>

using namespace std;



int main()
{

unsigned long int number = 1;
unsigned long int term = 1;
unsigned long int length= 1;

do
{
 number = number + 1;

 term = number;  

 length = 1;

 cout << "Testing number  = " << number << endl;

 while ( term != 1)
 {
    if (term % 2 == 0 )   
       term = term / 2 ;  
    else
       term = (3*term + 1);
    
    cout << " "  << term ;
    length = length + 1;
 };

cout << endl << endl;


 } while (length < 100);

cout << number << endl;

 

return 0;
}


