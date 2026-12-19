<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<c:set var="dateFormat" value="dd MMM yyyy"/>

<html>
<head>
	<title>View Schedule</title>
	<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/codebase/dhtmlx.css"/>">
	<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlxScheduler/codebase/dhtmlxscheduler.css"/>">
	<script src="<c:url value="/dhtmlx/common/dhtmlxcommon.js"/>"></script>
	<script src="<c:url value="/dhtmlx/common/dhtmlx.js"/>"></script>
	<script src="<c:url value="/dhtmlx/dhtmlxScheduler/codebase/dhtmlxscheduler.js"/>"></script>
	<script>

		function setUpScheduler(){

			dhtmlXScheduler.config.start_on_monday=false;
			dhtmlXScheduler.config.xml_date="%Y-%m-%d %H:%i";
			dhtmlXScheduler.config.hour_date="%H:%i %A";
			//scheduler.config.hour_size_px=25;
			dhtmlXScheduler.init('scheduler_here',new Date(),"day");
			dhtmlXScheduler.load("<c:url value="data/getJobTriggerTimes.jsp?jobName="/>${param.jobName}");

		}

	</script>
</head>



<body onload="setUpScheduler();">
<div id="scheduler_here" class="dhx_cal_container" style='width:100%; height:100%;'>
	<div class="dhx_cal_navline">
		<div class="dhx_cal_prev_button">&nbsp;</div>
		<div class="dhx_cal_next_button">&nbsp;</div>
		<div class="dhx_cal_today_button"></div>
		<div class="dhx_cal_date"></div>
		<div class="dhx_cal_tab" name="day_tab" style="right:204px;"></div>
		<div class="dhx_cal_tab" name="week_tab" style="right:140px;"></div>
		<div class="dhx_cal_tab" name="month_tab" style="right:76px;"></div>
	</div>
	<div class="dhx_cal_header">
	</div>
	<div class="dhx_cal_data">
	</div>
</div>
</body>
</html>