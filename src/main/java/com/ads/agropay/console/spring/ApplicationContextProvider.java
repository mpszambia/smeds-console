package com.ads.agropay.console.spring;

import org.springframework.beans.BeansException;
import org.springframework.context.ApplicationContext;
import org.springframework.context.ApplicationContextAware;

/**
 * Mobile Payment Solutions Ltd. Package: com.mps.com.ads.lafarge.mobile.util User: marcus Date: Mar 18, 2011 Time: 1:37:23
 * PM
 */
public class ApplicationContextProvider implements ApplicationContextAware {


    public void setApplicationContext(ApplicationContext applicationContext) throws BeansException {
        // Wiring the ApplicationContext into a static method
        SpringAppContext.setApplicationContext(applicationContext);
    }
}
