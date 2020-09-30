<%@ page import="com.ads.agropay.persistence.views.Input" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html>
<%
    Input input = (Input) session.getAttribute(Input.class.getName());
    pageContext.setAttribute("input",input);
%>
<head>
    <link rel=stylesheet href="<c:url value="/dhtmlx_v51/dhtmlxSuite_v51_std/codebase/dhtmlx.css"/>" type="text/css">
    <link rel=stylesheet href="<c:url value="/dhtmlx_v51/dhtmlxSuite_v51_std/skins/material/dhtmlx.css"/>" type="text/css">
    <link rel=stylesheet href="<c:url value="/dhtmlx_v51/dhtmlxSuite_v51_std/skins/skyblue/dhtmlx.css"/>" type="text/css">
    <script language="javascript" src="<c:url value="/dhtmlx_v51/dhtmlxSuite_v51_std/codebase/dhtmlx.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>
    <style>
        /* it's important to set width/height to 100% for full-screen init */
        html, body {
            width: 100%;
            height: 100%;
            margin: 0px;
            overflow: hidden;
        }
    </style>
    <script>

        var checkOK = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789";
        var myLayout,inputEditForm,toolbar;

        function doOnLoad() {
            myLayout = new dhtmlXLayoutObject({
                parent: document.body,  // parent container
                pattern: "1C",           // layout's pattern
                skin: "dhx_skyblue"     // optional, layout's skin
            });
            myLayout.cells("a").hideHeader();
            toolbar = myLayout.cells("a").attachToolbar();
            var url = "<c:url value="data/addImageForm.jsp"/>";
            inputEditForm = myLayout.cells("a").attachURL(url);
            inputEditForm.setSkin("dhx_skyblue");

        }

        function closeImageFormWindow(){
            parent.closeEditWindow(true);
        }

        function checkAlphaNum(checkStr) {
            var allValid = true;
            var ch;
            for (i = 0;  i < checkStr.length;  i++) {
                ch = checkStr.charAt(i);
                for (j = 0;  j < checkOK.length;  j++)
                    if (ch === checkOK.charAt(j))
                        break;
                if (j === checkOK.length) {
                    allValid = false;
                    break;
                }
            }
            return allValid;
        }

    </script>
</head>
<body onload="doOnLoad();">
</body>
</html>