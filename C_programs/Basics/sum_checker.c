#include <stdio.h>
#include <stdlib.h>
#include <string.h> 

// Function that adds two numbers to each other
int add_function(int a, int b) {
    return a + b;
}

int main() {
    int a;
    int b;
    int check1;
    int check2;
    printf("Enter two numbers to add:\n");
    printf("First number ->");
    check1 = scanf("%d", &a);
    printf("Second number ->");
    check2 = scanf("%d", &b);
    if (check1 == 0 && check2 == 0){
        printf("Sum: %d", add_function(a, b));
    }
    else {
        printf("Invalid input format, exiting program");
    }
    
}
