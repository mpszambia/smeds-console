package com.ads.agropay.console.services;

import com.ads.agropay.console.spring.SpringAppContext;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import javax.sql.DataSource;
import java.sql.Connection;

/**
 * Mobile Payment Solutions Ltd.
 * Project: agropay-console
 * Package: com.ads.agropay.console.services
 * Developer: marcus
 * Date: 14/07/2017
 * Time: 7:07 AM
 */
public class DatabaseConnector {

    private static final Logger log = LoggerFactory.getLogger(DatabaseConnector.class.getName());

    private static DataSource dataSource;

    public DatabaseConnector() {

    }

    public static Connection getConnection() {
        Connection conn = null;
        try {
            if(dataSource==null){
               init();
            }
            conn = dataSource.getConnection();
        } catch (Throwable var3) {
            var3.printStackTrace();
        }
        return conn;
    }

    private static void init(){
        dataSource = (DataSource) SpringAppContext.getApplicationContext().getBean("jndiDataSource");
    }
}



