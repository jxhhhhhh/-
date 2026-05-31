package com.campus.studybuddy.service;

import com.campus.studybuddy.dao.UserDAO;
import com.campus.studybuddy.model.User;
import com.campus.studybuddy.util.MD5Util;

public class UserService {
    private UserDAO userDAO = new UserDAO();

    public User register(User user) {
        User existUser = userDAO.findByUsername(user.getUsername());
        if (existUser != null) {
            return null;
        }

        user.setPassword(MD5Util.encrypt(user.getPassword()));
        user.setReputation(5.0);

        int userId = userDAO.insert(user);
        if (userId > 0) {
            user.setUserId(userId);
            return user;
        }
        return null;
    }

    public User login(String username, String password) {
        User user = userDAO.findByUsername(username);
        if (user != null) {
            if (MD5Util.verify(password, user.getPassword())) {
                return user;
            }
        }
        return null;
    }

    public User getUserById(int userId) {
        return userDAO.findById(userId);
    }

    public boolean updateUser(User user) {
        return userDAO.update(user);
    }
}
