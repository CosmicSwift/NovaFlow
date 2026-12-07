public class NovaOps {
    public static String op(String type, double a, double b) {
        double res = switch (type) {
            case "add" -> a + b; case "sub" -> a - b; case "mul" -> a * b;
            case "div" -> b != 0 ? a / b : 0; case "mod" -> ((a % b) + b) % b;
            case "rand" -> a + (Math.random() * (b - a)); default -> Math.round(a);
        };
        return String.format("{\"syntax\":\"@op.%s\",\"value\":%.4f}", type, res);
    }
}
