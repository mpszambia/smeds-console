<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.Input" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ImageType" %>
<%@ page import="java.net.URL" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<html>
<%
    Input input = (Input) session.getAttribute(Input.class.getName());
    URL location =  ConsoleApplicationCore.getInstance().getAgroPayPersistenceURL();
    String url = "/resources/files/upload/image";
    url = location.toString()+url;
    System.out.println("url = " + url);

    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    long userId = currentUser.getUserId();

    pageContext.setAttribute("url",url);
    pageContext.setAttribute("userId",userId);
    pageContext.setAttribute("url",url);
    pageContext.setAttribute("type", ImageType.PRODUCT.getType());
    pageContext.setAttribute("fileName", input.getInputId()+"-file.png");
%>
<head>
    <title></title>
    <style type="text/css">BODY {
        border: 0;
        margin: 0;
        cursor: default;
    }</style>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">

</head>
<body onload="refreshForm();">
<div id="form1" style="position:absolute; width:100%; height:90%; overflow:auto">
    <form action="${url}" method="post" enctype="multipart/form-data">
    <input type="file" name="uploadedFile" size="50" required="required" />
    <input type="hidden" name="imageType" value="${type}" size="50"  />
    <input type="hidden" name="entityId" value="${param.inputId}" size="50"  />
    <input type="hidden" name="createdBy" value="${userId}" size="50"  />
    <input type="hidden" name="fileName" value="${fileName}" size="50"  />
    <br />
    <input type="submit" value="Upload Image" />
    </form>
</div>

</body>
</html>