package com.ads.agropay.console.security.web;


import com.ads.agropay.persistence.security.views.Module;
import com.ads.agropay.persistence.security.views.Role;
import com.ads.agropay.persistence.security.views.User;

import java.util.Hashtable;

/**
 * Created by IntelliJ IDEA.
 * User: marcus
 * Date: Feb 24, 2009
 * Time: 3:27:06 PM
 * Purpose:
 * To change this template use File | Settings | File Templates.
 */
public interface AuthorizationManager {

    public static final String SessionAttributeName = "AuthorizationManager";

    public boolean isUserAuthorized(User user, String uri);

    public Hashtable<String, Role> getSystemRoles();

    public Hashtable<String,Module> getSystemModules();

}
