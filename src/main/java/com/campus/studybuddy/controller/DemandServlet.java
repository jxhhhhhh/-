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
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@WebServlet("/demand")
public class DemandServlet extends BaseServlet {

    private DemandDAO demandDAO = new DemandDAO();
    private UserDAO userDAO = new UserDAO();
    private Gson gson = new Gson();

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
        List<StudyDemand> demands = demandDAO.findAll();

        for (StudyDemand demand : demands) {
            User u = userDAO.findById(demand.getUserId());
            demand.setUser(u);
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
        int demandId = Integer.parseInt(demandIdStr);

        StudyDemand demand = demandDAO.findById(demandId);
        if (demand != null) {
            User user = userDAO.findById(demand.getUserId());
            demand.setUser(user);
        }

        Map<String, Object> map = new HashMap<>();
        map.put("code", 200);
        map.put("message", "获取成功");
        map.put("data", demand);

        resp.getWriter().write(gson.toJson(map));
        return null;
    }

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

        StudyDemand demand = demandDAO.findLatestByUserId(user.getUserId());

        Map<String, Object> map = new HashMap<>();
        map.put("code", 200);
        map.put("message", "获取成功");
        map.put("data", demand);

        resp.getWriter().write(gson.toJson(map));
        return null;
    }
}
