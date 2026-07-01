package com.campus.studybuddy.controller;

import com.campus.studybuddy.dao.UserDAO;
import com.campus.studybuddy.model.User;
import com.campus.studybuddy.service.UserService;
import com.google.gson.Gson;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.HashMap;
import java.util.Map;

@WebServlet("/user")
public class UserServlet extends BaseServlet {
    private final UserService userService = new UserService();
    private final UserDAO userDAO = new UserDAO();
    private final Gson gson = new Gson();

    /** 清除敏感字段，防止密码哈希和 API Key 泄露到前端 */
    private User sanitize(User user) {
        if (user == null) return null;
        user.setPassword(null);
        return user;
    }


    public String register(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String username = req.getParameter("username");
        String password = req.getParameter("password");
        String name = req.getParameter("name");
        String gender = req.getParameter("gender");
        String department = req.getParameter("department");
        String grade = req.getParameter("grade");
        String phone = req.getParameter("phone");
        String subjectTags = req.getParameter("subjectTags");
        String studyPreference = req.getParameter("studyPreference");

        User user = new User();
        user.setUsername(username);
        user.setPassword(password);
        user.setName(name);
        user.setGender(gender);
        user.setDepartment(department);
        user.setGrade(grade);
        user.setPhone(phone);
        user.setSubjectTags(subjectTags);
        user.setStudyPreference(studyPreference);

        User result = userService.register(user);
        Map<String, Object> map = new HashMap<>();

        if (result != null) {
            map.put("code", 200);
            map.put("message", "注册成功");
            map.put("data", sanitize(result));
        } else {
            map.put("code", 400);
            map.put("message", "注册失败，用户名可能已存在");
        }

        resp.getWriter().write(gson.toJson(map));
        return null;
    }

    public String login(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String username = req.getParameter("username");
        String password = req.getParameter("password");

        User user = userService.login(username, password);
        Map<String, Object> map = new HashMap<>();

        if (user != null) {
            HttpSession session = req.getSession();
            user.setPassword(null); // 不在 session 中保存密码哈希
            session.setAttribute("user", user);
            map.put("code", 200);
            map.put("message", "登录成功");
            map.put("data", sanitize(user));
        } else {
            map.put("code", 401);
            map.put("message", "用户名或密码错误");
        }

        resp.getWriter().write(gson.toJson(map));
        return null;
    }

    public String logout(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session != null) {
            session.invalidate();
        }
        Map<String, Object> map = new HashMap<>();
        map.put("code", 200);
        map.put("message", "退出登录成功");
        resp.getWriter().write(gson.toJson(map));
        return null;
    }

    public String getCurrentUser(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");
        Map<String, Object> map = new HashMap<>();

        if (user != null) {
            map.put("code", 200);
            map.put("message", "获取成功");
            map.put("data", sanitize(user));
        } else {
            map.put("code", 401);
            map.put("message", "未登录");
        }

        resp.getWriter().write(gson.toJson(map));
        return null;
    }

    public String update(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");
        Map<String, Object> map = new HashMap<>();

        if (user == null) {
            map.put("code", 401);
            map.put("message", "请先登录");
            resp.getWriter().write(gson.toJson(map));
            return null;
        }

        user.setName(req.getParameter("name"));
        user.setGender(req.getParameter("gender"));
        user.setPhone(req.getParameter("phone"));
        user.setDepartment(req.getParameter("department"));
        user.setGrade(req.getParameter("grade"));
        user.setSubjectTags(req.getParameter("subjectTags"));
        user.setStudyPreference(req.getParameter("studyPreference"));

        boolean ok = userDAO.update(user);
        if (ok) {
            session.setAttribute("user", user);
            map.put("code", 200);
            map.put("message", "保存成功");
            map.put("data", sanitize(user));
        } else {
            map.put("code", 500);
            map.put("message", "保存失败");
        }

        resp.getWriter().write(gson.toJson(map));
        return null;
    }
}
