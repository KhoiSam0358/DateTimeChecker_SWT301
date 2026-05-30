package datetimechecker.server;

import com.sun.net.httpserver.HttpExchange;
import com.sun.net.httpserver.HttpServer;
import java.io.IOException;
import java.io.OutputStream;
import java.net.InetSocketAddress;
import java.net.URLDecoder;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.HashMap;
import java.util.Map;

public final class DateTimeCheckerServer {
    private static final int DEFAULT_PORT = 3000;
    private static final Path WEB_ROOT = Path.of("..", "web_app").toAbsolutePath().normalize();

    private DateTimeCheckerServer() {
    }

    public static void main(String[] args) throws IOException {
        int port = getPort();
        HttpServer server = HttpServer.create(new InetSocketAddress(port), 0);
        server.createContext("/api/check-date", DateTimeCheckerServer::handleCheckDate);
        server.createContext("/", DateTimeCheckerServer::handleStaticFile);
        server.setExecutor(null);
        server.start();

        System.out.println("DateTimeChecker Java server is running at http://localhost:" + port);
    }

    private static int getPort() {
        String portValue = System.getenv("PORT");
        if (portValue == null || portValue.isBlank()) {
            return DEFAULT_PORT;
        }

        try {
            return Integer.parseInt(portValue);
        } catch (NumberFormatException exception) {
            return DEFAULT_PORT;
        }
    }

    private static void handleCheckDate(HttpExchange exchange) throws IOException {
        // CORS preflight
        if ("OPTIONS".equals(exchange.getRequestMethod())) {
            exchange.getResponseHeaders().set("Access-Control-Allow-Origin", "*");
            exchange.getResponseHeaders().set("Access-Control-Allow-Methods", "GET, OPTIONS");
            exchange.getResponseHeaders().set("Access-Control-Allow-Headers", "Content-Type");
            exchange.sendResponseHeaders(204, -1);
            return;
        }

        if (!"GET".equals(exchange.getRequestMethod())) {
            sendJson(exchange, 405, "{\"valid\":false,\"message\":\"Method not allowed.\"}");
            return;
        }

        Map<String, String> query = parseQuery(exchange.getRequestURI().getRawQuery());
        DateValidator.CheckResult result = DateValidator.check(
                query.get("day"),
                query.get("month"),
                query.get("year"));

        sendJson(exchange, 200, "{\"valid\":" + result.valid()
                + ",\"message\":\"" + escapeJson(result.message()) + "\"}");
    }

    private static void handleStaticFile(HttpExchange exchange) throws IOException {
        if (!"GET".equals(exchange.getRequestMethod())) {
            sendText(exchange, 405, "Method not allowed", "text/plain; charset=utf-8");
            return;
        }

        String rawPath = exchange.getRequestURI().getRawPath();
        String requestPath = "/".equals(rawPath) ? "/index.html" : rawPath;
        Path target = WEB_ROOT.resolve("." + URLDecoder.decode(requestPath, StandardCharsets.UTF_8)).normalize();

        if (!target.startsWith(WEB_ROOT)) {
            sendText(exchange, 403, "Forbidden", "text/plain; charset=utf-8");
            return;
        }

        if (!Files.isRegularFile(target)) {
            sendText(exchange, 404, "Not found", "text/plain; charset=utf-8");
            return;
        }

        byte[] content = Files.readAllBytes(target);
        exchange.getResponseHeaders().set("Content-Type", contentType(target));
        exchange.sendResponseHeaders(200, content.length);
        try (OutputStream output = exchange.getResponseBody()) {
            output.write(content);
        }
    }

    private static Map<String, String> parseQuery(String rawQuery) {
        Map<String, String> values = new HashMap<>();
        if (rawQuery == null || rawQuery.isBlank()) {
            return values;
        }

        for (String pair : rawQuery.split("&")) {
            String[] parts = pair.split("=", 2);
            String key = URLDecoder.decode(parts[0], StandardCharsets.UTF_8);
            String value = parts.length > 1
                    ? URLDecoder.decode(parts[1], StandardCharsets.UTF_8)
                    : "";
            values.put(key, value);
        }

        return values;
    }

    private static void sendJson(HttpExchange exchange, int statusCode, String json) throws IOException {
        exchange.getResponseHeaders().set("Access-Control-Allow-Origin", "*");
        sendText(exchange, statusCode, json, "application/json; charset=utf-8");
    }

    private static void sendText(
            HttpExchange exchange,
            int statusCode,
            String body,
            String contentType) throws IOException {
        byte[] content = body.getBytes(StandardCharsets.UTF_8);
        exchange.getResponseHeaders().set("Content-Type", contentType);
        exchange.sendResponseHeaders(statusCode, content.length);
        try (OutputStream output = exchange.getResponseBody()) {
            output.write(content);
        }
    }

    private static String contentType(Path path) {
        String fileName = path.getFileName().toString().toLowerCase();
        if (fileName.endsWith(".html")) {
            return "text/html; charset=utf-8";
        }
        if (fileName.endsWith(".css")) {
            return "text/css; charset=utf-8";
        }
        if (fileName.endsWith(".js")) {
            return "text/javascript; charset=utf-8";
        }
        if (fileName.endsWith(".json")) {
            return "application/json; charset=utf-8";
        }
        if (fileName.endsWith(".svg")) {
            return "image/svg+xml";
        }
        if (fileName.endsWith(".png")) {
            return "image/png";
        }
        if (fileName.endsWith(".jpg") || fileName.endsWith(".jpeg")) {
            return "image/jpeg";
        }
        if (fileName.endsWith(".ico")) {
            return "image/x-icon";
        }
        return "application/octet-stream";
    }

    private static String escapeJson(String value) {
        return value
                .replace("\\", "\\\\")
                .replace("\"", "\\\"");
    }
}
