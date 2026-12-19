package com.ads.agropay.console.security.web; /**
 * Mobile Payment Solutions Limited
 * User: marcus
 * Date: Mar 12, 2009
 * Time: 2:28:39 PM
 * Purpose:
 */


import com.ads.agropay.console.spring.SpringAppContext;
import com.ads.agropay.persistence.security.views.User;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import jakarta.servlet.http.*;

@Service
public class SecuritySessionListener implements ServletContextListener,
        HttpSessionListener, HttpSessionAttributeListener {


    private static final Logger log = LoggerFactory.getLogger(SecuritySessionListener.class.getName());

    @Autowired
    private SessionManager sessionManager;

    public SecuritySessionListener() {
        log.info("SecuritySessionListener.SecuritySessionListener");

    }


    /**
     * This method is called when the servlet context is
     * initialized(when the Web application is deployed).
     * You can initialize servlet context related data here.
     *
     * @param sce
     */
    public void contextInitialized(ServletContextEvent sce) {
        System.out.println("SecuritySessionListener.contextInitialized");
        try {


        } catch (Exception e) {
            e.printStackTrace();
        }

    }

    /**
     * This method is invoked when the Servlet Context
     * (the Web application) is undeployed or
     * Application Server shuts down.
     *
     * @param sce
     */
    public void contextDestroyed(ServletContextEvent sce) {

    }

    /**
     * Session is created.
     *
     * @param se
     */
    public void sessionCreated(HttpSessionEvent se) {

    }

    /**
     * @param se
     */
    public void sessionDestroyed(HttpSessionEvent se) {
        log.info("SecuritySessionListener.sessionDestroyed");
        //the session had a user object in it, make sure the access log is closed
        HttpSession session = se.getSession();
        Object object = session.getAttribute(User.SessionAttributeName);

        if (object != null)
            if (object instanceof User) {
                try {
                    User user = (User) object;
                    if (sessionManager == null) {
                        sessionManager = (SessionManager) SpringAppContext.getApplicationContext().getBean("sessionManager");
                    }
                    sessionManager.closeUserAccessLog(user);
                    //activeUsers.remove(user.getUserName());
                    //log.info("Active Users = " + activeUsers.toString());
                } catch (Exception ex) {
                    ex.printStackTrace();
                }
            }

    }


    /**
     * This method is called when an attribute
     * is added to a session.
     *
     * @param sbe
     */
    public void attributeAdded(HttpSessionBindingEvent sbe) {
        log.info("SecuritySessionListener.attributeAdded");
        HttpSession session = sbe.getSession();

        Object object = session.getAttribute(User.SessionAttributeName);
        if (object != null)
            if (object instanceof User) {
                try {
                    User user = (User) object;
                    //activeUsers.put(user.getUserName(), session);
                    //log.info("Active Users = " + activeUsers.toString());

                } catch (Exception ex) {
                    ex.printStackTrace();
                }
            }
    }

    /**
     * This method is called when an attribute
     * is removed from a session.
     *
     * @param sbe
     */
    public void attributeRemoved(HttpSessionBindingEvent sbe) {

    }

    /**
     * This method is invoked when an attibute
     * is replaced in a session.
     *
     * @param sbe
     */
    public void attributeReplaced(HttpSessionBindingEvent sbe) {

    }
}
