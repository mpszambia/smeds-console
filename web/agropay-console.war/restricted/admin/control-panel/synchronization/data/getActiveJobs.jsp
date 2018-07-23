<%--
  Created by IntelliJ IDEA.
  User: david.mulenga
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page import="com.mps.payments.integrations.lwsc.LWSCWorker" %>
<%@ page import="org.quartz.JobDetail" %>
<%@ page import="org.quartz.Trigger" %>
<%@ page import="org.quartz.impl.StdScheduler" %>
<%@ page import="javax.naming.InitialContext" %>
<%@ page import="java.util.Date" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>

<%

    JobDetail jobDetail = null;
    Trigger jobTrigger = null;
    Date lastFired = null;
    Date nextFire = null;
    String triggerGroupName = LWSCWorker.TRIGGER_GROUP_NAME;

    InitialContext ctx = null;
    try {
        ctx = new InitialContext();
        StdScheduler scheduler = (StdScheduler) ctx.lookup("Quartz");
        String[] jobNames = scheduler.getJobNames(triggerGroupName);
        out.println("<rows>");
        if (jobNames.length > 0) {
            for (String jobName : jobNames) {
                jobDetail = scheduler.getJobDetail(jobName, triggerGroupName);
                Trigger[] triggers = scheduler.getTriggersOfJob(jobName, triggerGroupName);
                int triggerCount = triggers.length;
                if (triggerCount == 1) {
                    lastFired = triggers[0].getPreviousFireTime();
                    nextFire = triggers[0].getNextFireTime();
                }

                out.println("<row id='" + jobName + "'>");
                out.println("<cell>");
                out.println("<![CDATA[<b>" + jobName +
                        "</b><br/> &nbsp; >Fired Last:&nbsp;" + lastFired +
                        "</b><br/> &nbsp; >Fires Next:&nbsp;" + nextFire +
                        "<br/> &nbsp; >Time Now:&nbsp;" + new Date(System.currentTimeMillis()) + "]]>");
                out.println("</cell>");
                out.println("</row>");
            }
        } else {
            out.println("<row id='0'>");
            out.println("<cell>");
            out.println("<![CDATA[<center>&nbsp;<i>No Jobs Found.</i></center>]]>");
            out.println("</cell>");
            out.println("</row>");
        }
        out.println("</rows>");
    } catch (Exception ex) {
        ex.printStackTrace();
    }
%>
