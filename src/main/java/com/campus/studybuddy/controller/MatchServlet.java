package com.campus.studybuddy.controller;

import com.campus.studybuddy.model.User;
import com.campus.studybuddy.service.MatchingService;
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

@WebServlet("/match")
public class MatchServlet extends BaseServlet {
    private MatchingService matchingService = new MatchingService();
    private Gson gson = new Gson();

    public String recommend(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");

        if (user == null) {
            Map<String, Object> map = new HashMap<>();
            map.put("code", 401);
            map.put("message", "请先登录");
            resp.getWriter().write(gson.toJson(map));
            return null;
        }

        List<MatchingService.MatchResult> recommendations = matchingService.getRecommendations(user, 10);

        Map<String, Object> map = new HashMap<>();
        map.put("code", 200);
        map.put("message", "获取成功");
        map.put("data", recommendations);

        resp.getWriter().write(gson.toJson(map));
        return null;
    }

    public String sendRequest(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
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
        String message = req.getParameter("message");

        Map<String, Object> map = new HashMap<>();
        map.put("code", 200);
        map.put("message", "请求已发送");

        resp.getWriter().write(gson.toJson(map));
        return null;
    }

    public String myRequests(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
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
