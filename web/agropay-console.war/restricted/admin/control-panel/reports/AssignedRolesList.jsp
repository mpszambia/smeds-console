<%@ page contentType="text/html" %>

<%@ taglib prefix="util" uri="mps-util" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>


<head>
	<title>Bayport UtiliPay Payment Gateway - Modules List</title>
	<script language="javascript" src="<c:url value="/javascript/ToolBarButtons.js"/>"></script>
	<script language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>
	<link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
	<style>.cell{ border-bottom: 1px #bbbbbb solid; }</style>
	<script language="javascript">
		function showObject(obj)
		{
			obj.visibility = "visible";
		}
		function hideObject(obj)
		{
			obj.visibility = "hidden";
		}

		var selectedItem = null;




		function pick(moduleRef)
		{
			document.getElementById("selectedModule").value=moduleRef;

			var el = getReal(window.event.srcElement, "tagName", "TR");
			if (selectedItem != el)
			{
				if (selectedItem != null)
				{
					unHighLight(selectedItem);
					selectedItem = el;
					highLight(el);
				}
				else
				{
					selectedItem = el;
					highLight(el);
				}
			}
		}

		function highLight(el)
		{
			el.style.background = "#9CBEE7";
			el.style.color = "black";
		}

		function unHighLight(el)
		{
			el.style.background = "";
			el.style.color = "windowtext";
		}

		function repositionDIV()
		{
			ListHeader.style.width=Math.max(document.body.clientWidth,10);
			divList.style.height=Math.max(document.body.clientHeight-ListHeader.offsetHeight,10);
			document.styleSheets[0].addRule("#divList","height: "+(document.body.clientHeight-ListHeader.offsetHeight));
		}

		function window.onload()
		{
			document.getElementById("divList").onscroll=new Function("ListHeader.style.marginLeft = -divList.scrollLeft");
			repositionDIV();
		}
	</script>

</head>
<sql:setDataSource dataSource="jdbc/ads"/>
<body onresize="repositionDIV();" onselectstart="return false;" background="<c:url value="/images/body_white.gif"/>" text="#000000" leftmargin="0" topmargin="0" marginwidth="0" marginheight="0" style="cursor:default;" scroll=yes>
<form action="" method="post" target="_parent" name="form1">
	<input type="hidden" name="selectedModule" id="selectedModule" value="-1">
	<table class="tblHeader" id="ListHeader" border="0" cellspacing="0" cellpadding="0">
		<tr>
			<td style="width:<c:out value="${param.frameWidth-5}"/>px;"><b>Role Name</b></td>
		</tr>
	</table>
	<sql:query var="activeRoles">
		select * from roles where active = true order by roleName asc
	</sql:query>
	<div id="divList">
		<table style="table-layout: fixed" border="0"  width="100%" cellspacing="0" cellpadding="0">
			<%--<c:if test="${availableModules.rowCount > 0}">--%>
				<c:if test="${!empty param.groupId }" >
					<input type="hidden" name="id" value="<c:out value="${param.roleId}"/>">
					<sql:query var="reportGroups" >
						select assignedRoles from canned_report_groups where groupId = ?
						<sql:param value="${param.groupId}"/>
					</sql:query>
				</c:if>
				<c:forEach items="${activeRoles.rows}" var="activeRole">
					<c:set var="roleCode" value="${activeRole.roleCode}"/>
					<c:set var="roleId" value="${activeRole.roleId}"/>
					<c:forEach items="${reportGroups.rows}" var="reportGroup">
						<c:set var="assignedRoles" value="${reportGroup.assignedRoles}"/>
						<c:choose>
							<c:when test="${fn:containsIgnoreCase(assignedRoles, roleCode)}" >
								<c:set var="checked" value="CHECKED"/>
							</c:when>
							<c:otherwise>
								<c:set var="checked" value=""/>
							</c:otherwise>
						</c:choose>
					</c:forEach>
					<tr height=20 ONSELECTSTART="return false;" style="cursor: hand; "  >
						<td class=cell style="width:60px;" >
							<nobr>
								<input type="checkbox"  ${checked} name="roles" value="${roleCode}" id="${roleCode}" onClick="parent.handleRoleSelection(this);">
								&nbsp;&nbsp;${activeRole.roleName}
								<br>
							</nobr>
						</td>
						<script>
							var el = document.getElementById("${roleCode}");
							parent.handleRoleSelection(el);
						</script>
					</tr>
				</c:forEach>
		</table>
	</div>
</form>
</body>




