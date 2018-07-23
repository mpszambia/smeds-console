<%--
  Created by IntelliJ IDEA.
  User: david.mulenga
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page import="com.mps.payments.integrations.lwsc.LWSCWorker" %>
<%@ page import="com.mps.util.CalendarUtility" %>
<%@ page import="org.quartz.Trigger" %>
<%@ page import="org.quartz.impl.StdScheduler" %>
<%@ page import="javax.naming.InitialContext" %>
<%@ page import="java.util.Date" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%

    //	out.println("<?xml version=\"1.0\" encoding=\"UTF-8\"?>");

    String jobName = request.getParameter("jobName");
    System.out.println("jobName = " + jobName);
    Trigger trigger = null;
    String description = "Task executed by ";
    String dateFormat = "yyyy-MM-dd HH:mm:ss";


    Date lastFired = null;
    Date nextFire = null;

    InitialContext ctx = null;
    out.println("<?xml version=\"1.0\" encoding=\"UTF-8\"?>");
    out.println("<data>");
    try {
        ctx = new InitialContext();
        StdScheduler scheduler = (StdScheduler) ctx.lookup("Quartz");

        Trigger[] triggers = scheduler.getTriggersOfJob(jobName, LWSCWorker.TRIGGER_GROUP_NAME);
        int i = triggers.length;
        if (triggers.length > 0) {
            trigger = triggers[0];
            nextFire = trigger.getNextFireTime();
        }

        out.println("<event id='" + i + "'>");
        out.println("<start_date>");
        out.println("<![CDATA[" + CalendarUtility.formatDate(nextFire, dateFormat) + "]]>");
        out.println("</start_date>");
        out.println("<end_date>");
        out.println("<![CDATA[" + CalendarUtility.formatDate(nextFire, dateFormat) + "]]>");
        out.println("</end_date>");
        out.println("<text>");
        out.println("<![CDATA[" + jobName + "]]>");
        out.println("</text>");
        out.println("<details>");
        out.println("<![CDATA[" + description + " " + jobName + "]]>");
        out.println("</details>");
        out.println("</event>");


    } catch (Exception ex) {
        ex.printStackTrace();
    } finally {
        out.write("</data>");
    }
%>
