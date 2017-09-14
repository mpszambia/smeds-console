<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>

<html>
<head>
	<title>Bayport UtiliPay Payment Gateway - Edit Report Group Information<c:forEach begin="1" end="200">&nbsp;</c:forEach></title>
	<link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
	<script type="text/javascript">
		function runReport(reportId){
			alert('Display Report Details here. Report Id = '+reportId);
		}
	</script>
	<style>
		BODY
		{
			border: 0;
			margin: 0;
			cursor: default;
		}

	</style>
	<script language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>
	<script language="javascript" src="<c:url value="/javascript/gen_validatorv31.js"/>"></script>	
</head>
<sql:setDataSource dataSource="jdbc/ads"/>
<c:set var="assignedFrameWidth" value="250"/>
<body bgcolor="#FFFFFF" text="#000000" background="<c:url value="/images/body_fill.gif"/>" leftmargin="0" topmargin="0" marginwidth="0" marginheight="0">
<form action="" method="post" name="form1">
	<table class="tblHeader" id="ListHeader" border="0" cellspacing="0" cellpadding="0">
		<tr>
			<td style="width:30%;"><b>Name</b></td>
			<td style="width:60%;"><b>Report File</b></td>
			<td style="width:10%;"><b>Active</b></td>
		</tr>
	</table>
	<sql:query var="groupReports">
		select * from canned_reports where reportGroupId = ?
		<sql:param value="${param.groupId}"/>
	</sql:query>
	<div id="divList">
		<table style="table-layout: fixed" border="0"  width="100%" cellspacing="0" cellpadding="0">
			<c:choose>
				<c:when test="${groupReports.rowCount>0}">
					<c:forEach items="${groupReports.rows}" var="groupReport">
						<c:set var="active" value="No"/>
						<c:set var="cellClass" value="inactive_cell"/>
						<c:if test="${groupReport.active==1}">
							<c:set var="active" value="Yes"/>
							<c:set var="cellClass" value="active_cell"/>
						</c:if>
						<tr height=20 onclick="runReport('${groupReport.reportId}');" ONSELECTSTART="return false;" style="cursor: hand; background-color:${bgcolor}; "  >
							<td class="${cellClass}" style="width:30%;" >
								<nobr>
									&nbsp;&nbsp;${groupReport.reportName}
								</nobr>
							</td>
							<td class="${cellClass}" style="width:60%;" >
								<nobr>
									&nbsp;&nbsp;${groupReport.reportQuery}
								</nobr>
							</td>
							<td class="${cellClass}" style="width:10%;" >
								<nobr>
									&nbsp;&nbsp;${active}
								</nobr>
							</td>
						</tr>
					</c:forEach>
				</c:when>
				<c:otherwise>
					<br><br><br><br>
					<tr>
						<td align="center" style="width:100%;" >
							<nobr>
								No reports have been defined for this group.
							</nobr>
						</td>
					</tr>
				</c:otherwise>
			</c:choose>
		</table>
	</div>
</form>
<script>


</script>
</body>

</html>

