package com.ads.agropay.console.tags;



import com.ads.agropay.persistence.security.views.User;
import org.apache.log4j.Logger;

import jakarta.servlet.jsp.tagext.TagSupport;

/**
 * User: steve
 * Date: Apr 4, 2003
 * Time: 1:05:29 PM
 */
public class BaseTagSupport extends TagSupport {

    private static final Logger log = Logger.getLogger(BaseTagSupport.class.getName());

    protected final String getUserName() {
        log.info("BaseTagSupport.getUserName");
        User user = (User) pageContext.getSession().getAttribute(User.SessionAttributeName);

        if (user == null) {
            return ("Unknown user");
        }
        return user.getUserName();
    }
}
