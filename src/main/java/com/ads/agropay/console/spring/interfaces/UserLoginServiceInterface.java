package com.ads.agropay.console.spring.interfaces;

/**
 * Mobile Payment Solutions Ltd.
 * Package: com.mps.ui.security.interfaces
 * User: marcus
 * Date: 2/15/12
 * Time: 10:14 AM
 *
 */



import com.ads.agropay.persistence.security.views.LoginAttempt;
import com.ads.agropay.persistence.security.views.User;
import com.ads.agropay.persistence.security.views.UserAccessLog;

import java.util.ArrayList;

public interface UserLoginServiceInterface  {


	void logout(String name);

	boolean isLoggedIn(String name);

    User authenticateUser(String name, String pwd);

    UserAccessLog createAccessLog(User user, String ip, String host);

    void updateUserAccessLog(UserAccessLog log);

    User getUserByUserName(String userName);

    int getUnsuccessfulLoginAttemptsCount(String userName);

    void createLoginAttempt(LoginAttempt loginAttempt);

    void lockUserAccount(User user);

    boolean isUserLoggedIn(String username);

    ArrayList<LoginAttempt> getUnsuccessfulLoginAttempts(String userName);

    void deActivateLoginAttempts(String userName);
}
