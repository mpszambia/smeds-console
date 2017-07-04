<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.CustomerResource" %>

<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%
    String customerName = pageContext.getRequest().getParameter("customerName");
    CustomerResource customerResource = ConsoleApplicationCore.getInstance().getCustomerResource();
    boolean customerExists = customerResource.getCustomerByCustomerName(customerName).isSuccess();
    pageContext.setAttribute("customerExists", customerExists);
%>
<script language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>
<script language="javascript">
    <c:choose>
    <c:when test="${customerExists}">
    var alertPath = '<c:url value="/Dialogs/SystemDialog.jsp"/>';
    alertDlg(alertPath, 'dvuExclamation', 'Customer "<c:out value="${param.customerName}" />" is already registered.', 350, 150, 'dvuOKOnly')
    </c:when>
    <c:otherwise>
    parent.closeWindow();
    </c:otherwise>
    </c:choose>
</script>