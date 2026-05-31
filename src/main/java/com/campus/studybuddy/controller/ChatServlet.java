package com.campus.studybuddy.controller;

import com.campus.studybuddy.dao.ChatDAO;
import com.campus.studybuddy.model.ChatMessage;
import com.campus.studybuddy.model.User;
import com.google.gson.Gson;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@WebServlet("/chat")
public class ChatServlet extends BaseServlet {
    private ChatDAO chatDAO = new ChatDAO();
    private Gson gson = new Gson();

    public String send(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");

        if (user == null) {
            Map<String, Object> map = new HashMap<>();
            map.put("code", 401);
            map.put("message", "请先登录");
            resp.getWriter().write(gson.toJson(map));
            return null;
        }

        String receiverIdStr = req.getParameter("receiverId");
        String content = req.getParameter("content");

        ChatMessage message = new ChatMessage();
        message.setSenderId(user.getUserId());
        message.setReceiverId(Integer.parseInt(receiverIdStr));
        message.setContent(content);

        int messageId = chatDAO.insert(message);

        Map<String, Object> map = new HashMap<>();
        if (messageId > 0) {
            map.put("code", 200);
            map.put("message", "发送成功");
            map.put("data", messageId);
        } else {
            map.put("code", 400);
            map.put("message", "发送失败");
        }

        resp.getWriter().write(gson.toJson(map));
        return null;
    }

    public String history(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");

        if (user == null) {
            Map<String, Object> map = new HashMap<>();
            map.put("code", 401);
            map.put("message", "请先登录");
            resp.getWriter().write(gson.toJson(map));
            return null;
        }

        String partnerIdStr = req.getParameter("partnerId");
        int partnerId = Integer.parseInt(partnerIdStr);

        List<ChatMessage> messages = chatDAO.findByUsers(user.getUserId(), partnerId);

        Map<String, Object> map = new HashMap<>();
        map.put("code", 200);
        map.put("message", "获取成功");
        map.put("data", messages);

        resp.getWriter().write(gson.toJson(map));
        return null;
    }

    public String myPartners(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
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
        map.put("message", "获取成功");
        map.put("data", null);

        resp.getWriter().write(gson.toJson(map));
        return null;
    }
}
