package com.campus.studybuddy.controller;

import com.campus.studybuddy.dao.DemandDAO;
import com.campus.studybuddy.dao.UserDAO;
import com.campus.studybuddy.model.StudyDemand;
import com.campus.studybuddy.model.User;
import com.google.gson.Gson;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

@WebServlet("/demand")
public class DemandServlet extends BaseServlet {

    private final DemandDAO demandDAO = new DemandDAO();
    private final UserDAO userDAO = new UserDAO();
    private final Gson gson = new Gson();

    /** 清除敏感字段 */
    private User sanitize(User user) {
        if (user == null) return null;
        user.setPassword(null);
        return user;
    }

    public String publish(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");

        if (user == null) {
            Map<String, Object> map = new HashMap<>();
            map.put("code", 401);
            map.put("message", "请先登录");
            resp.getWriter().write(gson.toJson(map));
            return null;
        }

        String category = req.getParameter("category");
        String subjectTag = req.getParameter("subjectTag");
        String goal = req.getParameter("goal");
        String schedule = req.getParameter("schedule");
        String locationPref = req.getParameter("locationPref");
        String studyMethod = req.getParameter("studyMethod");

        // 服务端校验必填字段
        Map<String, Object> valMap = new HashMap<>();
        if (category == null || category.trim().isEmpty() || subjectTag == null || subjectTag.trim().isEmpty() || goal == null || goal.trim().isEmpty()) {
            valMap.put("code", 400);
            valMap.put("message", "分类、学科标签和目标为必填项");
            resp.getWriter().write(gson.toJson(valMap));
            return null;
        }

        // 目标描述至少 10 字
        if (goal.trim().length() < 10) {
            valMap.put("code", 400);
            valMap.put("message", "目标描述至少 10 个字");
            resp.getWriter().write(gson.toJson(valMap));
            return null;
        }

        StudyDemand demand = new StudyDemand();
        demand.setUserId(user.getUserId());
        demand.setCategory(category);
        demand.setSubjectTag(subjectTag);
        demand.setGoal(goal);
        demand.setSchedule(schedule);
        demand.setLocationPref(locationPref);
        demand.setStudyMethod(studyMethod);
        demand.setStatus("pending");

        int demandId = demandDAO.insert(demand);

        Map<String, Object> map = new HashMap<>();
        if (demandId > 0) {
            map.put("code", 200);
            map.put("message", "发布成功");
            map.put("data", demandId);
        } else {
            map.put("code", 400);
            map.put("message", "发布失败");
        }

        resp.getWriter().write(gson.toJson(map));
        return null;
    }

    public String list(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String category = req.getParameter("category");
        List<StudyDemand> demands = demandDAO.findByCategory(category);

        // 批量查询用户（解决 N+1 问题）
        Set<Integer> userIdSet = new LinkedHashSet<>();
        for (StudyDemand d : demands) {
            userIdSet.add(d.getUserId());
        }
        List<Integer> userIds = new ArrayList<>(userIdSet);
        Map<Integer, User> userMap = userDAO.findByIds(userIds);
        for (StudyDemand demand : demands) {
            User u = userMap.get(demand.getUserId());
            demand.setUser(sanitize(u));
        }

        Map<String, Object> map = new HashMap<>();
        map.put("code", 200);
        map.put("message", "获取成功");
        map.put("data", demands);

        resp.getWriter().write(gson.toJson(map));
        return null;
    }

    public String detail(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String demandIdStr = req.getParameter("demandId");
        Map<String, Object> map = new HashMap<>();

        try {
            int demandId = Integer.parseInt(demandIdStr);
            StudyDemand demand = demandDAO.findById(demandId);
            if (demand == null) {
                map.put("code", 404);
                map.put("message", "需求不存在");
            } else {
                User user = userDAO.findById(demand.getUserId());
                demand.setUser(sanitize(user));
                map.put("code", 200);
                map.put("message", "获取成功");
                map.put("data", demand);
            }
        } catch (NumberFormatException e) {
            map.put("code", 400);
            map.put("message", "参数错误");
        }

        resp.getWriter().write(gson.toJson(map));
        return null;
    }

    // 返回当前用户所有需求（列表，用于个人中心）
    public String myDemands(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");

        if (user == null) {
            Map<String, Object> map = new HashMap<>();
            map.put("code", 401);
            map.put("message", "请先登录");
            resp.getWriter().write(gson.toJson(map));
            return null;
        }

        List<StudyDemand> demands = demandDAO.findByUserId(user.getUserId());

        Map<String, Object> map = new HashMap<>();
        map.put("code", 200);
        map.put("message", "获取成功");
        map.put("data", demands);

        resp.getWriter().write(gson.toJson(map));
        return null;
    }

    // 更新需求
    public String update(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");

        if (user == null) {
            Map<String, Object> map = new HashMap<>();
            map.put("code", 401);
            map.put("message", "请先登录");
            resp.getWriter().write(gson.toJson(map));
            return null;
        }

        String demandIdStr = req.getParameter("demandId");
        Map<String, Object> map = new HashMap<>();

        try {
            int demandId = Integer.parseInt(demandIdStr);

            // 校验归属权
            StudyDemand demand = demandDAO.findById(demandId);
            if (demand == null || demand.getUserId() != user.getUserId()) {
                map.put("code", 403);
                map.put("message", "无权操作");
            } else if ("matched".equals(demand.getStatus())) {
                map.put("code", 400);
                map.put("message", "已匹配的需求不能编辑");
            } else {
                String category = req.getParameter("category");
                String subjectTag = req.getParameter("subjectTag");
                String goal = req.getParameter("goal");

                // 校验必填字段
                if (category == null || category.trim().isEmpty() || subjectTag == null || subjectTag.trim().isEmpty() || goal == null || goal.trim().isEmpty()) {
                    map.put("code", 400);
                    map.put("message", "分类、学科标签和目标为必填项");
                } else if (goal.trim().length() < 10) {
                    map.put("code", 400);
                    map.put("message", "目标描述至少 10 个字");
                } else {
                    demand.setCategory(category);
                    demand.setSubjectTag(subjectTag);
                    demand.setGoal(goal);
                    demand.setSchedule(req.getParameter("schedule"));
                    demand.setLocationPref(req.getParameter("locationPref"));
                    demand.setStudyMethod(req.getParameter("studyMethod"));

                    boolean ok = demandDAO.update(demand);
                    map.put("code", ok ? 200 : 500);
                    map.put("message", ok ? "更新成功" : "更新失败");
                }
            }
        } catch (NumberFormatException e) {
            map.put("code", 400);
            map.put("message", "参数错误");
        }

        resp.getWriter().write(gson.toJson(map));
        return null;
    }

    // 关闭/删除需求
    public String delete(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");

        if (user == null) {
            Map<String, Object> map = new HashMap<>();
            map.put("code", 401);
            map.put("message", "请先登录");
            resp.getWriter().write(gson.toJson(map));
            return null;
        }

        String demandIdStr = req.getParameter("demandId");
        Map<String, Object> map = new HashMap<>();

        try {
            int demandId = Integer.parseInt(demandIdStr);

            // 只能删除自己的需求
            StudyDemand demand = demandDAO.findById(demandId);
            if (demand == null || demand.getUserId() != user.getUserId()) {
                map.put("code", 403);
                map.put("message", "无权操作");
            } else if ("matched".equals(demand.getStatus())) {
                map.put("code", 400);
                map.put("message", "已匹配的需求不能删除");
            } else {
                boolean ok = demandDAO.delete(demandId);
                map.put("code", ok ? 200 : 500);
                map.put("message", ok ? "已删除" : "删除失败");
            }
        } catch (NumberFormatException e) {
            map.put("code", 400);
            map.put("message", "参数错误");
        }

        resp.getWriter().write(gson.toJson(map));
        return null;
    }
}
