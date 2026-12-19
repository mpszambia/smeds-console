/*
 * Copyright (c) 2013. Mobile Payment Solutions Limited.
 */

package com.ads.agropay.console.spring;

/**
 * Mobile Payment Solutions Ltd.
 * Package: com.mps.ui.security
 * User: marcus
 * Date: 2/15/12
 * Time: 11:41 AM
 */

import com.ads.agropay.console.security.web.SessionManager;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.dao.DataAccessException;
import org.springframework.security.crypto.password.PasswordEncoder;

public class ApplicationPasswordEncoder extends SessionManager
        implements PasswordEncoder {

    private static final Logger log = LoggerFactory.getLogger(ApplicationPasswordEncoder.class.getName());

    public ApplicationPasswordEncoder() {
    }

    public String encodePassword(String rawPassword, Object salt) throws DataAccessException {
        log.info("ApplicationPasswordEncoder.encodePassword");
        return encryptPassword(rawPassword);
    }

    public String decodePassword(String encodedPassword) {
        return decryptPassword(encodedPassword);
    }


    public boolean isPasswordValid(String encodedPassword, String candidatePassword, Object salt)
            throws DataAccessException {
        log.info("ApplicationPasswordEncoder.isPasswordValid");
        boolean passwordValid = candidatePassword.equals(encodedPassword);
        log.info("passwordValid = " + passwordValid);
        return true;
    }

    @Override
    public String encode(CharSequence rawPassword) {
        return "";
    }

    @Override
    public boolean matches(CharSequence rawPassword, String encodedPassword) {
        return false;
    }
}
