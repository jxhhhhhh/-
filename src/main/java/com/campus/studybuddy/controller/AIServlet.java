package com.campus.studybuddy.controller;

import com.campus.studybuddy.dao.UserDAO;
import com.campus.studybuddy.model.User;
import com.google.gson.Gson;
import com.google.gson.JsonObject;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStreamReader;
import java.net.HttpURLConnection;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.util.HashMap;
import java.util.Map;

@WebServlet("/ai")
public class AIServlet extends BaseServlet {
    private UserDAO userDAO = new UserDAO();
    private Gson gson = new Gson();

    /**
     * 保存AI配置
     */
    public String saveConfig(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");

        if (user == null) {
            Map<String, Object> map = new HashMap<>();
            map.put("code", 401);
            map.put("message", "请先登录");
            resp.getWriter().write(gson.toJson(map));
            return null;
        }

        String aiApiType = req.getParameter("aiApiType");
        String aiApiKey = req.getParameter("aiApiKey");
        String aiApiEndpoint = req.getParameter("aiApiEndpoint");

        // 更新用户的AI配置
        user.setAiApiType(aiApiType);
        user.setAiApiKey(aiApiKey);
        user.setAiApiEndpoint(aiApiEndpoint);

        boolean success = userDAO.updateAIConfig(user);

        Map<String, Object> map = new HashMap<>();
        if (success) {
            map.put("code", 200);
            map.put("message", "配置保存成功");
            session.setAttribute("user", user);
        } else {
            map.put("code", 400);
            map.put("message", "保存失败");
        }

        resp.getWriter().write(gson.toJson(map));
        return null;
    }

    /**
     * 获取AI配置
     */
    public String getConfig(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");

        if (user == null) {
            Map<String, Object> map = new HashMap<>();
            map.put("code", 401);
            map.put("message", "请先登录");
            resp.getWriter().write(gson.toJson(map));
            return null;
        }

        Map<String, Object> map = new HashMap<>();
        map.put("code", 200);
        map.put("data", Map.of(
                "aiApiType", user.getAiApiType(),
                "hasConfigured", user.hasAIConfigured()
        ));

        resp.getWriter().write(gson.toJson(map));
        return null;
    }

    /**
     * 调用AI聊天接口
     */
    public String chat(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");

        if (user == null) {
            Map<String, Object> map = new HashMap<>();
            map.put("code", 401);
            map.put("message", "请先登录");
            resp.getWriter().write(gson.toJson(map));
            return null;
        }

        // 检查是否配置了AI
        if (!user.hasAIConfigured()) {
            Map<String, Object> map = new HashMap<>();
            map.put("code", 400);
            map.put("message", "请先在个人中心配置AI API");
            resp.getWriter().write(gson.toJson(map));
            return null;
        }

        String message = req.getParameter("message");
        if (message == null || message.trim().isEmpty()) {
            Map<String, Object> map = new HashMap<>();
            map.put("code", 400);
            map.put("message", "请输入消息");
            resp.getWriter().write(gson.toJson(map));
            return null;
        }

        try {
            String response = callAI(user, message);
            Map<String, Object> map = new HashMap<>();
            map.put("code", 200);
            map.put("message", "success");
            map.put("data", Map.of("response", response));
            resp.getWriter().write(gson.toJson(map));
        } catch (Exception e) {
            e.printStackTrace();
            Map<String, Object> map = new HashMap<>();
            map.put("code", 500);
            map.put("message", "AI调用失败：" + e.getMessage());
            resp.getWriter().write(gson.toJson(map));
        }

        return null;
    }

    /**
     * 调用外部AI API
     */
    private String callAI(User user, String message) throws Exception {
        String apiType = user.getAiApiType();
        String apiKey = user.getAiApiKey();
        String endpoint = user.getAiApiEndpoint();

        // 根据不同的API类型构建请求
        switch (apiType) {
            case "openai":
                return callOpenAI(apiKey, endpoint, message);
            case "baidu":
                return callBaiduAI(apiKey, endpoint, message);
            case "ali":
                return callAliAI(apiKey, endpoint, message);
            case "tencent":
                return callTencentAI(apiKey, endpoint, message);
            default:
                return callOpenAI(apiKey, endpoint, message);
        }
    }

    private String callOpenAI(String apiKey, String endpoint, String message) throws Exception {
        if (endpoint == null || endpoint.isEmpty()) {
            endpoint = "https://api.openai.com/v1/chat/completions";
        }

        URL url = new URL(endpoint);
        HttpURLConnection conn = (HttpURLConnection) url.openConnection();
        conn.setRequestMethod("POST");
        conn.setRequestProperty("Content-Type", "application/json");
        conn.setRequestProperty("Authorization", "Bearer " + apiKey);
        conn.setDoOutput(true);

        JsonObject body = new JsonObject();
        body.addProperty("model", "gpt-3.5-turbo");
        
        JsonObject messageObj = new JsonObject();
        messageObj.addProperty("role", "user");
        messageObj.addProperty("content", message);
        
        com.google.gson.JsonArray messages = new com.google.gson.JsonArray();
        messages.add(messageObj);
        body.add("messages", messages);

        body.addProperty("temperature", 0.7);
        body.addProperty("max_tokens", 2000);

        byte[] outputBytes = body.toString().getBytes(StandardCharsets.UTF_8);
        conn.getOutputStream().write(outputBytes);

        BufferedReader reader = new BufferedReader(new InputStreamReader(conn.getInputStream(), StandardCharsets.UTF_8));
        StringBuilder sb = new StringBuilder();
        String line;
        while ((line = reader.readLine()) != null) {
            sb.append(line);
        }
        reader.close();

        JsonObject response = gson.fromJson(sb.toString(), JsonObject.class);
        return response.getAsJsonArray("choices")
                .get(0).getAsJsonObject()
                .get("message").getAsJsonObject()
                .get("content").getAsString();
    }

    private String callBaiduAI(String apiKey, String endpoint, String message) throws Exception {
        // 简化实现，返回模拟响应
        return "【百度文心一言】\n\n" + message + "\n\n这是来自百度AI的响应。请确保已正确配置API密钥和Endpoint。";
    }

    private String callAliAI(String apiKey, String endpoint, String message) throws Exception {
        return "【阿里云通义千问】\n\n" + message + "\n\n这是来自阿里云AI的响应。请确保已正确配置API密钥和Endpoint。";
    }

    private String callTencentAI(String apiKey, String endpoint, String message) throws Exception {
        return "【腾讯混元大模型】\n\n" + message + "\n\n这是来自腾讯AI的响应。请确保已正确配置API密钥和Endpoint。";
    }
}
