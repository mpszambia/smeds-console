<%@ page contentType="text/html" %>

<%@ taglib prefix="util" uri="mps-util" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>


<head>
	<title>UtiliPay Payment Gateway - Modules List</title>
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
<form action="../ChangeModuleRoleDefault.jsp" method="post" target="_parent" name="form1">
	<input type="hidden" name="selectedModule" id="selectedModule" value="-1">
	<table class="tblHeader" id="ListHeader" border="0" cellspacing="0" cellpadding="0">
		<tr>
			<td style="width:<c:out value="${param.frameWidth-5}"/>px;">Module</td>
		</tr>
	</table>
	<sql:query var="availableRoles" >
		select * from service_modules where active = true order by moduleName asc
	</sql:query>
	<div id="divList">
		<table style="table-layout: fixed" border="0"  width="100%" cellspacing="0" cellpadding="0">
			<%--<c:if test="${availableModules.rowCount > 0}">--%>
				<c:if test="${!empty param.roleId }" >
					<input type="hidden" name="id" value="<c:out value="${param.roleId}"/>">
					<sql:query var="assignedModules" >
						select accessModules from roles where roleId = ?
						<sql:param value="${param.roleId}"/>
					</sql:query>
				</c:if>
				<c:forEach items="${availableRoles.rows}" var="moduleList">
					<c:set var="moduleCode" value="${moduleList.moduleCode}"/>
					<c:set var="moduleId" value="${moduleList.moduleId}"/>
					<c:forEach items="${assignedModules.rows}" var="roleModules">
						<c:set var="accessModules" value="${roleModules.accessModules}"/>
						<c:choose>
							<c:when test="${fn:containsIgnoreCase(accessModules, moduleCode)}" >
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
								<input type="checkbox" name="modules" value="<c:out value="${moduleCode}"/>" id="<c:out value="${moduleId}"/>" onClick="parent.handleModule(this);" <c:out value="${checked}" /> >
								<img style="position: relative; left: 4" src="<c:url value="/images/icons/"/><c:out value="${moduleList.moduleIcon}"/>" width="16" height="16" >
								&nbsp;&nbsp;<c:out value="${moduleList.moduleName}"/>
								<br>
							</nobr>
						</td>
						<script>
							var el = document.getElementById("<c:out value="${moduleId}"/>");
							parent.handleModule(el);
						</script>
					</tr>
				</c:forEach>
			<%--</c:if>--%>
		</table>
	</div>
</form>
</body>




