package pk.edu.comsats.csc418;

public class Calculator {

    private static final int K = 10; // (215 % 9) + 2 = 8 + 2 = 10
    private static final int C = 99;  // 215 % 13 = 7

    public int add(int a, int b) {
        return a + b;
    }

    public int subtract(int a, int b) {
        return a - b;
    }

    public int multiply(int a, int b) {
        return a * b;
    }

    public int divide(int a, int b) {
        if (b == 0) {
            throw new IllegalArgumentException("Cannot divide by zero");
        }
        return a / b;
    }

    public int score(int x) {
        return x * K + C;
    }
}
