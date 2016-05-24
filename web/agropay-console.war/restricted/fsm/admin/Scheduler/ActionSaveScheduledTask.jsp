<%@ page import="com.mps.transfers.ApplicationSingleton" %>
<%@ page import="com.mps.transfers.Constants" %>
<%@ page import="com.mps.util.scheduler.quartz.QuartzScheduledTask" %>
<%@ page import="com.mps.util.scheduler.quartz.QuartzScheduledTaskUtil" %>
<%@ page import="org.quartz.SchedulerException" %>
<%@ page import="org.quartz.impl.StdScheduler" %>
<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Dec 9, 2010
  Time: 2:30:44 AM
  To change this template use File | Settings | File Templates.
--%>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>

<%@ taglib prefix="actions" uri="mps-actions" %>


<%
    String taskName = request.getParameter("txtTaskName");
    String taskDescription = request.getParameter("txtTaskDescription");
    String taskType = request.getParameter("cmbTaskType");
    String cronExpression = request.getParameter("txtExecutionTime");
    String actv = request.getParameter("chkActive");
    String schdld = request.getParameter("chkScheduled");
    String schdlrId = request.getParameter("communicatorId");

    actv = (actv != null) ? "true" : "false";
    schdld = (schdld != null) ? "true" : "false";
    schdlrId = (schdlrId != null) ? schdlrId : "0";

    Boolean active = Boolean.parseBoolean(actv);
    Boolean scheduled = Boolean.parseBoolean(schdld);
    Boolean unschedule = false;

    long communicatorId = Integer.parseInt(schdlrId);

    QuartzScheduledTask scheduledTask = QuartzScheduledTaskUtil.getScheduledTasks(" WHERE communicatorId = " + communicatorId).get(0);

    if (scheduledTask.getActive() && scheduledTask.getScheduled() && (!scheduled || !active))
        unschedule = true;

    scheduledTask.setActive(active);
    scheduledTask.setCronExpression(cronExpression);
    scheduledTask.setScheduled(scheduled);
    scheduledTask.setTaskDescription(taskDescription);
    scheduledTask.setTaskName(taskName);
    scheduledTask.setTaskType(taskType);

    QuartzScheduledTaskUtil.updateScheduledTask(scheduledTask);

    if (unschedule) {
        String triggerName = scheduledTask.getTaskName().replaceAll(" ", "_") + "_" + scheduledTask.getTaskType() + "_Trigger";
        StdScheduler scheduler = ApplicationSingleton.getStdScheduler();

        String[] jobGroups;
        String[] jobsInGroup;
        int i;
        int j;


        try {

            String jobName = "";
            if (scheduledTask.getTaskType().equalsIgnoreCase(Constants.TASK_TYPE_GENERATE_REPORT))
                jobName = Constants.TASK_TYPE_GENERATE_REPORT;
            else if (scheduledTask.getTaskType().equalsIgnoreCase(Constants.TASK_TYPE_SEND_MAIL))
                jobName = Constants.TASK_TYPE_SEND_MAIL;
            else if (scheduledTask.getTaskType().equalsIgnoreCase(Constants.TASK_TYPE_GENERAL))
                jobName = Constants.TASK_TYPE_GENERAL;

            scheduler.unscheduleJob(triggerName, "DEFAULT");
//            scheduler.deleteJob(jobName, scheduledTask.getGroupId());
//            scheduler.removeTriggerListener(triggerName);


//            jobGroups = scheduler.getJobGroupNames();
//             System.out.println("** AFTER UNSCHEDULING ** ");
//            for (i = 0; i < jobGroups.length; i++) {
//
//                System.out.println("Group: " + jobGroups[i] + " contains the following jobs");
//
//                jobsInGroup = scheduler.getJobNames(jobGroups[i]);
//
//                for (j = 0; j < jobsInGroup.length; j++) {
//                    System.out.println("- " + jobsInGroup[j]);
//                }
//            }
        } catch (SchedulerException ex) {
            ex.printStackTrace();
        }
    }


    System.out.println("*** taskName = " + taskName);
    System.out.println("*** taskDescription = " + taskDescription);
    System.out.println("*** taskType = " + taskType);
    System.out.println("*** cronExpression = " + cronExpression);
    System.out.println("*** active = " + active);
    System.out.println("*** scheduled = " + scheduled);


%>

