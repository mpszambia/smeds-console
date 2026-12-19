/*
 * Copyright �.
 */
package com.ads.agropay.console.security.web;

import com.ads.agropay.console.spring.interfaces.UserLoginServiceInterface;
import com.ads.agropay.persistence.security.encryption.DESEncrypter;
import com.ads.agropay.persistence.security.exceptions.AuthenticationException;
import com.ads.agropay.persistence.security.exceptions.InvalidSessionException;
import com.ads.agropay.persistence.security.exceptions.SessionCreationException;
import com.ads.agropay.persistence.security.views.User;
import com.ads.agropay.persistence.security.views.UserAccessLog;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;
import java.net.InetAddress;
import java.net.UnknownHostException;
import java.sql.Timestamp;


/**
 * @author Owner
 */

@Service
public class SessionManager {

    static final Logger log = LoggerFactory.getLogger(SessionManager.class.getName());

    @Autowired
    private UserLoginServiceInterface userLoginServiceInterface;

    public  HttpSession createSession(HttpServletRequest req) throws AuthenticationException, SessionCreationException {

        HttpSession session = null;

        try {
            String name = req.getParameter("username");
            String pwd = req.getParameter("password");

            User user;
            pwd = encryptPassword(pwd);
            /*authenticate user*/
            user = userLoginServiceInterface.authenticateUser(name, pwd);
            session = createSession(req, user);

        } catch (Exception ex) {
            ex.printStackTrace();
        }

        return session;
    }

    /**
     * This method works just like the parent method, except we alread have the user in this case, so no need to authenticate
     *
     * @param req
     * @param user
     * @return
     * @throws import com.ads.agropay.persistence.security.exceptions.AuthenticationException;
     */
    public  HttpSession createSession(HttpServletRequest req, User user) throws SessionCreationException, AuthenticationException {

        HttpSession session = null;
        if (user != null) {
            try {
                session = req.getSession(true);
                if (session == null) {
                    throw new SessionCreationException("Unable to create session in method SessionManager.createSession");//call was unsuccessful, notify user
                }
                //log the user's access
                user = openUserAccessLog(user, req);
                session.setAttribute(User.SessionAttributeName, user);
            } catch (Exception ex) {
                ex.printStackTrace();
            }

        } else {//no data found for this user, throw an authentication exception
            throw new AuthenticationException("UserView is null.");
        }
        return session;
    }

    public  User openUserAccessLog(User user, HttpServletRequest request) throws Exception {

        try {
            if (user != null) {
                String ip = request.getRemoteAddr();
                String host = null;
                try {
                    InetAddress ad = InetAddress.getByName(ip);
                    host = ad.getHostName();
                } catch (UnknownHostException e) {
                    e.printStackTrace();
                }

                //register this access
                UserAccessLog log = userLoginServiceInterface.createAccessLog(user, ip, host);
                user.setAccessLog(log);

            }

        } catch (Exception ex) {
            ex.printStackTrace();
        }
        return user;
    }

    public  User openUserAccessLog(User user, String ip, String host) throws Exception {

        try {
            if (user != null) {
                //register this access
                UserAccessLog log = userLoginServiceInterface.createAccessLog(user, ip, host);
                user.setAccessLog(log);
            }

        } catch (Exception ex) {
            ex.printStackTrace();
        }
        return user;
    }


    public  boolean closeUserAccessLog(User user) throws Exception {
        boolean isLogClosed = false;
        try {
            if (user != null) {
                UserAccessLog log = user.getAccessLog();
                if (log != null) {
                    Timestamp tm = log.getLoginTime();
                    if (tm != null) {
                        log.setLogoutTime(new Timestamp(System.currentTimeMillis()));
                        log.setLoggedIn(false);
                        userLoginServiceInterface.updateUserAccessLog(log);
                        isLogClosed = true;
                    }
                }
            }

        } catch (Exception ex) {
            isLogClosed = false;
            ex.printStackTrace();
        }

        return isLogClosed;
    }

    /**
     * @param req
     */
    public  void invalidateSession(HttpServletRequest req) {
        HttpSession session = getCurrentSession(req);
        invalidateSession(session);

    }

    public  void invalidateSession(HttpSession session) {

        try {
            User user = SessionManager.getCurrentSessionUser(session);
            //now log this user out in application, do it explicitly, even though session listener closes it when destroyed
            closeUserAccessLog(user);
            if (session != null)
                session.invalidate();
        } catch (Exception ex) {
            ex.printStackTrace();
        }
    }

    /**
     * **********************************************************
     *
     * @param
     * @return ***********************************************************
     */
    public static String encryptPassword(String pwd) {
        String encrypted = "";
        try {
            // Encrypt
            encrypted = DESEncrypter.getEncrypter().encrypt(pwd);

        } catch (Exception e) {
            e.printStackTrace();
        }
        return encrypted;

    }

    /**
     * **********************************************************
     *
     * @param
     * @return ***********************************************************
     */
    public static String decryptPassword(String pwd) {

        String decrypted = "";
        try {
            // Encrypt
            decrypted = DESEncrypter.getEncrypter().decrypt(pwd);

        } catch (Exception e) {
            e.printStackTrace();
        }
        return decrypted;


    }

    /**
     * **********************************************************
     *
     * @param
     * @return ***********************************************************
     */
    public  boolean isUserAuthorized(HttpServletRequest req, String moduleRights) throws InvalidSessionException {

        //return true;

        moduleRights = moduleRights.trim();//single character string from module

        boolean authorized = false;
        String sessionRights = getRights(req);
        //System.out.println("SessionManager-->isUserAuthorized(): UserView rights >> "+sessionRights);
        if (sessionRights.indexOf("A") != -1) {//admin, allow right away
            //System.out.println("SessionManager-->isUserAuthorized(): Granting Admin (Universal) access to module "+moduleRights);
            return true;
        }
        int index = sessionRights.indexOf(moduleRights);//do the session rights include this module?
        if (index != -1) {//if so,
            authorized = true;//then allow
            //System.out.println("SessionManager-->isUserAuthorized(): Granting access to module "+moduleRights);
        }
        if (!authorized) {
            System.out.println("SessionManager-->isUserAuthorized(): Denied access to module " + moduleRights + ". Rights are : " + sessionRights);
        }
        return authorized;

    }

    /**
     * *************************************************************
     *
     * @param
     * @return **************************************************************
     */
    public  boolean isUserDefault(HttpServletRequest req) throws InvalidSessionException {

        boolean authorized = false;
        String sessionRights = getRights(req);
        //System.out.println("SessionManager-->isUserAuthorized(): UserView rights >> "+sessionRights);
        if (sessionRights.indexOf("R") != -1) {//admin, allow right away
            //System.out.println("SessionManager-->isUserAuthorized(): Granting Admin (Universal) access to module "+moduleRights);
            return true;
        }
        if (!authorized) {
            System.out.println("SessionManager-->isUserAuthorized(): Denied access to Report. Rights are : " + sessionRights);
        }
        return authorized;

    }

    /**
     * **********************************************************
     *
     * @param
     * @return ***********************************************************
     */
    public  String getUserName(HttpServletRequest req) throws InvalidSessionException {
        String name = null;
        HttpSession session = getCurrentSession(req);
        if (session != null) {
            name = (String) session.getAttribute("username");
            if (name == null)
                throw new InvalidSessionException();
        } else {
            throw new InvalidSessionException();
        }
        return name;
    }

    /**
     * **********************************************************
     *
     * @param
     * @return ***********************************************************
     */
    public  String getEpassword(HttpServletRequest req) throws InvalidSessionException {
        String ep = null;
        HttpSession session = getCurrentSession(req);
        if (session != null) {

            ep = (String) session.getAttribute("epassword");

            if (ep == null)
                throw new InvalidSessionException();
        } else {
            throw new InvalidSessionException();
        }
        return ep;

    }


    /**
     * **********************************************************
     * Function checks to see if rights are Delete rights
     *
     * @param
     * @return ***********************************************************
     */
    public  boolean isUserManager(HttpServletRequest req) throws InvalidSessionException {

        boolean manager = false;
        manager = isUserAuthorized(req, "D");//check to see if user is a manager, look for 'D' right
        return manager;
    }


    /**
     * **********************************************************
     * Function checks to see if rights are Delete rights
     *
     * @param
     * @return ***********************************************************
     */
    public  boolean isUserAdmin(HttpServletRequest req) throws InvalidSessionException {

        boolean admin = false;
        admin = isUserAuthorized(req, "A");//check to see if user is an admin, look for 'A' right
        return admin;


    }

    /**
     * **********************************************************
     *
     * @param
     * @return The permissions if valid, null if not
     * ***********************************************************
     */
    public  String getRights(HttpServletRequest req) throws InvalidSessionException {
        String rights = null;
        HttpSession session = getCurrentSession(req);
        if (session != null) {
            rights = (String) session.getAttribute("rights");

            if (rights == null)
                throw new InvalidSessionException("Rights are not set for this user.");
        } else {
            throw new InvalidSessionException();
        }
        return rights;

    }

    /**
     * **********************************************************
     *
     * @param
     * @return ***********************************************************
     */
    public  HttpSession getCurrentSession(HttpServletRequest req) {

        return req.getSession(false);

    }

    /**
     * @param req
     * @return
     */
    public  User getCurrentSessionUser(HttpServletRequest req) {
        HttpSession session = getCurrentSession(req);
        return getCurrentSessionUser(session);
    }

    public static User getCurrentSessionUser(HttpSession session) {

        Object object = null;
        User user = new User();
        if (session != null)
            object = session.getAttribute(User.SessionAttributeName);
        else
            return user;
        if (object != null)
            if (object instanceof User)
                user = (User) object;

        return user;
    }

    public  boolean isUserOnline(String username) {
        boolean online = false;

        return online;
    }


    public void deRegisterSession(String username) {

    }
}
