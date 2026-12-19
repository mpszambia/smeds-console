/*
 * Copyright (c) 2013. Mobile Payment Solutions Limited.
 */

package com.ads.agropay.console.spring;

/**
 * Mobile Payment Solutions Ltd.
 * Package: com.mps.ui.security
 * User: marcus
 * Date: 2/15/12
 * Time: 10:12 AM
 *
 */


import com.ads.agropay.console.services.ConsoleApplicationCore;
import com.ads.agropay.console.spring.interfaces.UserLoginServiceInterface;
import com.ads.agropay.persistence.rest.resources.LocationResource;
import com.ads.agropay.persistence.rest.resources.UserResource;
import com.ads.agropay.persistence.rest.resources.UserRoleResource;
import com.ads.agropay.persistence.security.views.LoginAttempt;
import com.ads.agropay.persistence.security.views.User;
import com.ads.agropay.persistence.security.views.UserAccessLog;
import com.ads.agropay.persistence.views.RestResponse;
import org.slf4j.LoggerFactory;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;
import org.slf4j.Logger;

import jakarta.annotation.PostConstruct;
import java.util.ArrayList;


@Service("userLoginServiceBean")
public class UserLoginServiceBean implements UserLoginServiceInterface {

    private static final String internalHashKey = "magicInternalHashKeyForAutomaticLoginAfterRegistration";
    private static final Logger log = LoggerFactory.getLogger(UserLoginServiceBean.class.getName());

    private UserResource userResource;
    private UserRoleResource userRoleResource;
    private LocationResource locationResource;



    public UserLoginServiceBean() {

    }

    @PostConstruct
    private void init(){
        userResource = ConsoleApplicationCore.getInstance().getUserResource();
        userRoleResource =  ConsoleApplicationCore.getInstance().getUserRoleResource();
        locationResource = ConsoleApplicationCore.getInstance().getLocationResource();
    }


    @Override
    public void logout(String name) {

    }

    @Override
    public boolean isLoggedIn(String userName) {
        log.info("UserLoginServiceImpl.isLoggedIn");
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        return isAuthenticated(authentication);

    }

    @Override
    public User authenticateUser(String name, String pwd) {
        return userResource.authenticateUser(name,pwd);
    }

    @Override
    public UserAccessLog createAccessLog(User user, String ip, String host) {
        return null;
    }

    @Override
    public void updateUserAccessLog(UserAccessLog log) {

    }

    @Override
    public User getUserByUserName(String userName) {
        User user = new User();
        RestResponse<User> restResponse = userResource.getUser(userName);
        if(restResponse.isSuccess()){
            user = restResponse.getPayload();
        }
        return user;
    }

    @Override
    public int getUnsuccessfulLoginAttemptsCount(String userName) {
        return 0;
    }

    @Override
    public void createLoginAttempt(LoginAttempt loginAttempt) {

    }

    @Override
    public void lockUserAccount(User user) {

    }

    @Override
    public boolean isUserLoggedIn(String username) {
        return false;
    }

    @Override
    public ArrayList<LoginAttempt> getUnsuccessfulLoginAttempts(String userName) {
        return null;
    }

    @Override
    public void deActivateLoginAttempts(String userName) {

    }


    private boolean isAuthenticated(Authentication authentication) {

        log.info("UserLoginServiceImpl.isAuthenticated");
        log.info("authentication.toString() = " + authentication.toString());

        boolean is = authentication.isAuthenticated();
        log.info(" isAuthenticated = " + is);
        return is;
//return authentication != null && !(authentication instanceof AnonymousAuthenticationToken) && authentication.isAuthenticated();
    }


}
