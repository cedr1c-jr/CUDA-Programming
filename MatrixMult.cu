#include "cuda_runtime.h"
#include "device_launch_parameters.h"

#include <stdio.h>
__global__ void MatrixMult(int* a, int* b, int* c, int rows, int cols) {
    int col = blockIdx.x * 2 + threadIdx.x;
    int row = blockIdx.y * 2 + threadIdx.y;

    if (row < 3 && col < 3) {
        for (int i = 0; i < cols; i++) {
            c[row * cols + col] += a[row * cols + i] * b[col + (i * cols)];
        }
    }

    return;
}


int main() {
    int rows = 3;
    int cols = 3;

    int a[9] = {1, 2, 3, 4, 5, 6, 7, 8, 9};
    int b[9] = {1, 2, 3, 4, 5, 6, 7, 8, 9};
    int c[9] = { 0 };

    int *cudaA = 0;
    int *cudaB = 0;
    int *cudaC = 0;

    cudaMalloc(&cudaA, sizeof(a));
    cudaMalloc(&cudaB, sizeof(b));
    cudaMalloc(&cudaC, sizeof(c));

    cudaMemcpy(cudaA, a, sizeof(a), cudaMemcpyHostToDevice);
    cudaMemcpy(cudaB, b, sizeof(b), cudaMemcpyHostToDevice);

    dim3 threadsPerBlock(2, 2);
    dim3 gridSize(2, 2);

    MatrixMult<<<gridSize, threadsPerBlock>>>(cudaA, cudaB, cudaC, 3, 3);

    cudaMemcpy(c, cudaC, sizeof(c), cudaMemcpyDeviceToHost);

    for (int row = 0; row < 3; row++) {
        for (int col = 0; col < 3; col++) {
            printf("%d ", c[row * cols + col]);
        }
        printf("\n");
    }

    return 0;
}