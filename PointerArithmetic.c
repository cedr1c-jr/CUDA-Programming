#include <stdio.h>

int main() {
    int* arrayPointer = 0;

    int arr[3][3] = {
        {1, 2, 3},
        {4, 5, 6},
        {7, 8, 9}
    };

    arrayPointer = &arr[0][0];
    
    for (int i = 0; i < 9; i++) {
        printf("%d\n", *arrayPointer);
        arrayPointer++;
    }


    return 0;
}