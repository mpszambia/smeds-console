package com.ads.agropay.console.security.web;


import com.ads.agropay.persistence.rest.resources.RoleResource;
import com.ads.agropay.persistence.security.views.Role;
import com.ads.agropay.persistence.security.views.User;

import java.util.Hashtable;
import java.util.List;

/**
 * Created by IntelliJ IDEA.
 * User: marcus
 * Date: Feb 24, 2009
 * Time: 3:53:45 PM
 * Purpose: Default Implementation of AuthorizationManager.  Loads mappings from a Properties file and compares URI
 * with user's roles.
 * To change this template use File | Settings | File Templates.
 */
public class AuthorizationManagerDefaultImpl {

    private Hashtable<String, Role> systemRoles;

    private RoleResource roleResource;

    /**
     * Load mappings from a properties file on the file system.
     */
    public AuthorizationManagerDefaultImpl() {
        //load all roles and keep within
        systemRoles = new Hashtable<String, Role>();

        try {

            List<Role> roles = roleResource.getActiveRoles().getPayload().getValues();

            for (int i = 0; i < roles.size(); i++) {
                Role role = roles.get(i);
                systemRoles.put(role.getRoleName(), role);
            }
        } catch (Exception ex) {
            ex.printStackTrace();
        }
    }

    protected Hashtable<String, Role> getSystemRoles() {
        return systemRoles;
    }

    /**
     * Returns boolean indicating whether user has the appropriate role for the specified URI.
     *
     * @param user
     * @param uri
     * @return
     */
    public boolean isUserAuthorized(User user, String uri) {
        long roleId = user.getCurrentRole().getRoleId();
        //if user is one of the roles in the role table, then okay
        for (Role role : this.systemRoles.values()) {
            if (role.getRoleId() == roleId) {
                if (role.isAdmin())
                    return true;
                if (role.isManager())
                    return true;
                if (role.isGeneralUser())
                    return true;
            }
        }

        return false;
    }


}
