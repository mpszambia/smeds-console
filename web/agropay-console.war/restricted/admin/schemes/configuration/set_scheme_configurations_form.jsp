<%@ page import="com.ads.agropay.persistence.views.Scheme" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html>
<%
    Scheme scheme = (Scheme) session.getAttribute(Scheme.class.getName());
    pageContext.setAttribute("scheme",scheme);

%>
<head>
    <link rel=stylesheet href="<c:url value="/dhtmlx_v51/dhtmlxSuite_v51_std/codebase/dhtmlx.css"/>" type="text/css">
    <link rel=stylesheet href="<c:url value="/dhtmlx_v51/dhtmlxSuite_v51_std/skins/material/dhtmlx.css"/>" type="text/css">
    <link rel=stylesheet href="<c:url value="/dhtmlx_v51/dhtmlxSuite_v51_std/skins/skyblue/dhtmlx.css"/>" type="text/css">
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>
    <script language="javascript" src="<c:url value="/dhtmlx_v51/dhtmlxSuite_v51_std/codebase/dhtmlx.js"/>"></script>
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
        var pageLayout,permissionsForm;

        function doOnLoad() {
            pageLayout = new dhtmlXLayoutObject({
                parent: document.body,  // parent container
                pattern: "1C",           // layout's pattern
                skin: "dhx_skyblue"     // optional, layout's skin
            });

            pageLayout.cells("a").hideHeader();
            permissionsForm = pageLayout.cells("a").attachForm();
            permissionsForm.loadStruct('<c:url value="data/generateSchemeConfigurationForm.jsp"/>',doOnPermissionFormGenerated);
            permissionsForm.setSkin("dhx_skyblue");

        }


        function doOnPermissionFormGenerated(){
            permissionsForm.attachEvent("onChange", updateSchemeConfiguration);
        }


        function updateSchemeConfiguration(configId, columnId, state) {
            //alert(configId);
            var url;
            pageLayout.cells("a").progressOn();
            if(configId.indexOf('_') !== -1) {
                url = "<c:url value="../actions/actionUpdateSchemeConfiguration.jsp"/>?configId=" + configId + "&state=" + state;
                var ajaxRequest = GetBrowserXMLHttpRequest();
                // Create a function that will receive data sent from the server
                ajaxRequest.onreadystatechange = function () {
                    if (ajaxRequest.readyState === 4) {
                        var response = ajaxRequest.responseText;
                        response = response.trim();
                        var resultList = response.split('|');
                        if (resultList.length > 1) {
                            var code = resultList[0];
                            if (code === '0') {
                                //update successful, refresh satellite grid
                                alert(resultList[1]);
                            } else {
                                //not successful with update, notify user
                                alert(resultList[1]);
                            }
                        }
                        pageLayout.cells("a").progressOff();
                    }
                };
                ajaxRequest.open("GET", url, true);
                ajaxRequest.send(null);
            }
        }

    </script>
</head>
<body onload="doOnLoad();">
</body>
</html>