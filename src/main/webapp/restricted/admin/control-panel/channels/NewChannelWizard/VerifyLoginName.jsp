<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="util" uri="mps-util" %>

<util:noCache/>

<sql:setDataSource dataSource="jdbc/ads"/>
<sql:query var="userCheck">
   select userId from users where username=?
   <sql:param value="${param.login}"/>
</sql:query>

<script language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>
<script language="javascript">
   <c:choose>
      <c:when test="${userCheck.rowCount == 0}">
         parent.LoginNameOk();
      </c:when>
      <c:otherwise>
         var alertpath='<c:url value="/Dialogs/SystemDialog.jsp"/>';
         alertDlg(alertpath,'dvuExclamation','Login Name "<c:out value="${param.login}" />" is already in use. Please enter a different Login Name!',0,0,'dvuOKOnly')
      </c:otherwise>
   </c:choose>
</script>