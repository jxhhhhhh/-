package com.campus.studybuddy.controller;

import com.campus.studybuddy.dao.MatchRecordDAO;
import com.campus.studybuddy.dao.RatingDAO;
import com.campus.studybuddy.dao.UserDAO;
import com.campus.studybuddy.model.MatchRecord;
import com.campus.studybuddy.model.Rating;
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

@WebServlet("/rating")
public class RatingServlet extends BaseServlet {
    private final RatingDAO ratingDAO = new RatingDAO();
    private final MatchRecordDAO matchRecordDAO = new MatchRecordDAO();
    private final UserDAO userDAO = new UserDAO();
    private final Gson gson = new Gson();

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

        int ratedId, score;
        try {
            ratedId = Integer.parseInt(ratedIdStr);
            score = Integer.parseInt(scoreStr);
        } catch (NumberFormatException e) {
            map.put("code", 400);
            map.put("message", "参数错误");
            resp.getWriter().write(gson.toJson(map));
            return null;
        }

        // 校验：不能评价自己
        if (ratedId == user.getUserId()) {
            map.put("code", 400);
            map.put("message", "不能评价自己");
            resp.getWriter().write(gson.toJson(map));
            return null;
        }

        // 校验：两人之间必须有匹配记录
        MatchRecord matchRecord = matchRecordDAO.findActiveByUsers(user.getUserId(), ratedId);
        if (matchRecord == null) {
            map.put("code", 400);
            map.put("message", "只能评价你的学习搭子");
            resp.getWriter().write(gson.toJson(map));
            return null;
        }

        // 校验：评分范围 1-5
        if (score < 1 || score > 5) {
            map.put("code", 400);
            map.put("message", "评分范围为 1-5");
            resp.getWriter().write(gson.toJson(map));
            return null;
        }

        // 校验：评价内容长度
        if (content != null && content.length() > 500) {
            map.put("code", 400);
            map.put("message", "评价内容不能超过500字");
            resp.getWriter().write(gson.toJson(map));
            return null;
        }

        // 校验：同一匹配关系不能重复评价（高效单条查询）
        if (ratingDAO.existsByRaterAndRatedAndMatch(user.getUserId(), ratedId, matchRecord.getMatchId())) {
            map.put("code", 400);
            map.put("message", "你已经评价过该搭子了");
            resp.getWriter().write(gson.toJson(map));
            return null;
        }

        Rating rating = new Rating();
        rating.setRaterId(user.getUserId());
        rating.setRatedId(ratedId);
        rating.setMatchId(matchRecord.getMatchId());
        rating.setScore(score);
        rating.setContent(content != null ? content : "");

        int ratingId = ratingDAO.insert(rating);

        if (ratingId > 0) {
            // 重新计算并更新被评价用户的信誉度
            double avg = ratingDAO.getAverageRating(ratedId);
            userDAO.updateReputation(ratedId, avg);

            // 如果被评价的是当前用户，同步更新 session 中的信誉度
            if (ratedId == user.getUserId()) {
                user.setReputation(avg);
                session.setAttribute("user", user);
            }

            map.put("code", 200);
            map.put("message", "评价成功");
            map.put("data", ratingId);
        } else {
            map.put("code", 400);
            map.put("message", "评价失败");
        }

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

        List<Rating> received = ratingDAO.findByRatedIdWithRater(user.getUserId());
        List<Rating> given = ratingDAO.findByRaterIdWithRated(user.getUserId());

        Map<String, Object> result = new HashMap<>();
        result.put("received", received);
        result.put("given", given);

        Map<String, Object> map = new HashMap<>();
        map.put("code", 200);
        map.put("message", "获取成功");
        map.put("data", result);

        resp.getWriter().write(gson.toJson(map));
        return null;
    }
}
