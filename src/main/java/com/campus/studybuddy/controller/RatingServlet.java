package com.campus.studybuddy.controller;

import com.campus.studybuddy.model.User;
import com.google.gson.Gson;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.HashMap;
import java.util.Map;

@WebServlet("/rating")
public class RatingServlet extends BaseServlet {
    private Gson gson = new Gson();

    public String submit(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");

        if (user == null) {
            Map<String, Object> map = new HashMap<>();
            map.put("code", 401);
            map.put("message", "请先登录");
            resp.getWriter().write(gson.toJson(map));
            return null;
        }

        String ratedIdStr = req.getParameter("ratedId");
        String scoreStr = req.getParameter("score");
        String content = req.getParameter("content");

        Map<String, Object> map = new HashMap<>();
        map.put("code", 200);
        map.put("message", "评价成功");

        resp.getWriter().write(gson.toJson(map));
        return null;
    }

    public String myRatings(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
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
