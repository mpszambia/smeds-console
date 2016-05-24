<%@ page import="com.mps.ibps.business.WorksheetController" %>
<%@ page import="com.mps.ibps.data.views.WorkPackage" %>
<%@ page import="com.mps.security.data.views.User" %>
<%@ page import="com.mps.utils.WorkPackageStates" %>
<%--
 Created by IntelliJ IDEA.
 User: david.mulenga
 Date: Aug 21, 2012
 Time: 3:07:15 PM
 To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="util" uri="mps-util" %>

<util:noCache/>
<%
    WorkPackage workPackage = new WorkPackage();
    boolean isPendingReview = false;
    boolean isPendingAuthorization = false;
    boolean isAuthorized = false;
    boolean isSubmittedForPayment = false;
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    try {
        long packageId = Long.valueOf(request.getParameter("packageId"));
        workPackage = WorksheetController.getInstance().getWorkPackageById(packageId);

        if (workPackage.getState() == WorkPackageStates.WP_ST_APPROVED) {
            isPendingReview = true;
        } else if (workPackage.getState() == WorkPackageStates.WP_ST_REVIEWED) {
            isPendingAuthorization = true;
        } else if (workPackage.getState() == WorkPackageStates.WP_ST_AUTHORIZED) {
            isAuthorized = true;
        } else if (workPackage.getState() == WorkPackageStates.WP_ST_PAYMENT_PROCESSING) {
            isSubmittedForPayment = true;
        }

    } catch (Exception ex) {
        ex.printStackTrace();
    }

    pageContext.setAttribute("currentUser", currentUser);
    pageContext.setAttribute("workPackage", workPackage);
    pageContext.setAttribute("isPendingReview", isPendingReview);
    pageContext.setAttribute("isPendingAuthorization", isPendingAuthorization);
    pageContext.setAttribute("isAuthorized", isAuthorized);
    pageContext.setAttribute("isSubmittedForPayment", isSubmittedForPayment);
%>
<html>
<head>
<title>Work Package</title>
<link rel="stylesheet" type="text/css" href="<c:url value="/css/applicationStyle.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout_full.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlx.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/layout/codebase/skins/dhtmlxlayout_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar.css"/>">

<script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout_full.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>

<script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar_start.js"/>"></script>

<script type="text/javascript" language="javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
<script type="text/javascript" language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>
<script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>
<script type="text/javascript" src="<c:url value="/javascript/WindowTracking.js"/>"></script>

<script type="text/javascript">

var dhxModuleLayout,dhxMainLayout;
var dhxToolbar;
var appSkin = 'dhx_skyblue';
var searchValue = '';

function setupLayout() {

    var obj = document.getElementById("packageSubmissions");
    dhxMainLayout = new dhtmlXLayoutObject(obj, "1C", appSkin);
    dhxMainLayout.cells("a").hideHeader();

    dhxToolbar = dhxMainLayout.cells("a").attachToolbar();
    dhxToolbar.setSkin(appSkin);

    setupToolBar(dhxToolbar);

    dhxModuleLayout = dhxMainLayout.cells("a").attachLayout("2U");
    dhxModuleLayout.cells("a").hideHeader();
    dhxModuleLayout.cells("b").hideHeader();
    dhxModuleLayout.cells("a").setWidth(335);

    submissionsGrid();

    loadNoContext();

}

function loadNoContext() {
    var contextUrl = '<c:url value="noContext.jsp"/> ';
    dhxModuleLayout.cells("b").attachURL(contextUrl);
}

function setupToolBar(toolbar) {

    toolbar.setIconsPath("<c:url value="/images/icons/" />");

    if (${currentUser.financialReviewer}) {
        toolbar.addButton('btnReview', 4, "Approve", "check2.png", "check2-inactive.png");
        toolbar.setItemToolTip('btnReview', 'Approve Work Package ~ ${workPackage.packageName}');
        toolbar.addSeparator("sep1", 3);
        toolbar.addButton('btnDontReview', 4, "Reject", "cross.gif", "cross-inactive.gif");
        toolbar.setItemToolTip('btnDontReview', 'Reject Work Package ~ ${workPackage.packageName}');

        if (${!isPendingReview}) {
            toolbar.disableItem('btnReview');
            toolbar.disableItem('btnDontReview');
        }
        /*
         toolbar.addSeparator("sep1", 3);
         toolbar.addButton('btnPrint', 4, "Print", "button_print.gif", "button_print-inactive.gif");
    <%--toolbar.setItemToolTip('btnPrint', 'Print Payment schedule for  ~ ${workPackage.packageName}');--%>
         toolbar.disableItem('btnPrint');*/
    }

    if (${currentUser.financialAuthorizer}) {

        if (${isPendingAuthorization}) {
            toolbar.addButton('btnAuthorize', 1, "Authorize", "check2.png", "check2-inactive.png");
            toolbar.setItemToolTip('btnAuthorize', 'Authorize Work Package ~ ${workPackage.packageName}');

            toolbar.addSeparator("sep2", 2);
            toolbar.addButton('btnSubmitPayment', 3, "Submit for Payment", "safe_into2.png", "safe_into2-inactive.png");
            toolbar.setItemToolTip('btnSubmitPayment', 'Submit work package  ~ ${workPackage.packageName} for payment');

            toolbar.addSeparator("sep3", 4);
            toolbar.addButton('btnPrint', 5, "Print", "button_print.gif", "button_print-inactive.gif");
            toolbar.setItemToolTip('btnPrint', 'Print Payment schedule for  ~ ${workPackage.packageName}');

            toolbar.addSeparator("sep4", 6);
            toolbar.addButton('btnDontAuthorize', 7, "Reject", "cross.gif", "cross-inactive.gif");
            toolbar.setItemToolTip('btnDontAuthorize', 'Reject Work Package ~ ${workPackage.packageName}');

        }
        else if (${isAuthorized || isSubmittedForPayment}) {
            toolbar.addButton('btnSubmitPayment', 1, "Submit for Payment", "safe_into2.png", "safe_into2-inactive.png");
            toolbar.setItemToolTip('btnSubmitPayment', 'Submit work package  ~ ${workPackage.packageName} for payment');

            toolbar.addSeparator("sep1", 2);
            toolbar.addButton('btnPrint', 3, "Print", "button_print.gif", "button_print-inactive.gif");
            toolbar.setItemToolTip('btnPrint', 'Print Payment schedule for  ~ ${workPackage.packageName}');


            if (${isSubmittedForPayment}) {
                toolbar.setItemToolTip('btnSubmitPayment', 'Work package  ~ ${workPackage.packageName} already submitted for payment');

            }
        }

        toolbar.disableItem('btnSubmitPayment');
        toolbar.disableItem('btnPrint');


        if (${isAuthorized}) {
            toolbar.enableItem('btnSubmitPayment');

        }
        if (${isSubmittedForPayment}) {
            toolbar.enableItem('btnPrint');
        }
    }

    toolbar.attachEvent("onClick", onButtonClick);
}

function onButtonClick(buttonId) {
    if (buttonId == 'btnReview') {
        reviewWorkPackage();
    }
    else if (buttonId == 'btnDontReview') {
        rejectReviewWorkPackage();
    }
    else if (buttonId == 'btnAuthorize') {
        authorizeWorkPackage();
    }
    else if (buttonId == 'btnDontAuthorize') {
        unauthorizeWorkPackage();
    }
    else if (buttonId == 'btnSubmitPayment') {
        requestWorkPackagePayment();
    } else if (buttonId == 'btnPrint') {

        printWorkPackage();
    }
}

function submissionsGrid() {
    dhxModuleLayout.cells("a").setText("Submissions");
    dhxModuleLayout.cells("a").showHeader();

    var gridUrl = "<c:url value="submissionsGrid.jsp"/>?packageId=${param.packageId}&searchValue=" + searchValue;

    dhxModuleLayout.cells("a").attachURL(gridUrl);
}

function loadWorkPackages()
{
    //parent is sub_payments.jsp
    parent.workPackageGrid();
}

function moduleProgressOn() {
    dhxMainLayout.cells("a").progressOn();

}

function moduleProgressOff() {
    dhxMainLayout.cells("a").progressOff();
}

function progressOn() {
    //parent is sub_payments.jsp
    parent.moduleProgressOn();
}
function progressOff() {
    //parent is sub_payments.jsp
    parent.moduleProgressOff();
}

function displaySubmission(submissionId) {
    var idList = submissionId.split('*');
    if (idList.length > 2) {

        var packageId = idList[0];
        var districtId = idList[1];
        var districtName = idList[2];

        dhxModuleLayout.cells("b").attachURL('<c:url value="/restricted/modules/payments/pending/viewSubmission.jsp"/>?packageId=' + packageId + '&districtId=' + districtId + '&districtName=' + districtName);
    }
}


function reviewWorkPackage() {
    progressOn();

    dhxToolbar.disableItem('btnReview');
    dhxToolbar.disableItem('btnDontReview');


    var color_success = 'green';
    var color_error = 'red';

    var url = "<c:url value="actionReviewWorkPackage.jsp"/>?packageId=${param.packageId}";
    var ajaxRequest = GetBrowserXMLHttpRequest();

    // Create a function that will receive data sent from the server
    ajaxRequest.onreadystatechange = function() {
        if (ajaxRequest.readyState == 4) {
            var response = ajaxRequest.responseText;
            response = response.trimAll();

            var resultList = response.split('|');
            if (resultList.length > 1) {
                var code = resultList[0];

                if (code == 0) {
                    loadWorkPackages();
                }
            }

            progressOff();
        }
    };
    ajaxRequest.open("GET", url, true);
    ajaxRequest.send(null);
}

function rejectReviewWorkPackage() {
    progressOn();
    dhxToolbar.disableItem('btnReview');
    dhxToolbar.disableItem('btnDontReview');

    var color_success = 'green';
    var color_error = 'red';

    var url = "<c:url value="actionRejectReviewWorkPackage.jsp"/>?packageId=${param.packageId}";
    var ajaxRequest = GetBrowserXMLHttpRequest();

    // Create a function that will receive data sent from the server
    ajaxRequest.onreadystatechange = function() {
        if (ajaxRequest.readyState == 4) {
            var response = ajaxRequest.responseText;
            response = response.trimAll();

            var resultList = response.split('|');
            if (resultList.length > 1) {
                loadWorkPackages();
            }

            progressOff();

        }
    };
    ajaxRequest.open("GET", url, true);
    ajaxRequest.send(null);
}

function authorizeWorkPackage() {
    progressOn();

    dhxToolbar.disableItem('btnAuthorize');
    dhxToolbar.disableItem('btnDontAuthorize');


    var color_success = 'green';
    var color_error = 'red';

    var url = "<c:url value="actionAuthorizeWorkPackage.jsp"/>?packageId=${param.packageId}";
    var ajaxRequest = GetBrowserXMLHttpRequest();

    // Create a function that will receive data sent from the server
    ajaxRequest.onreadystatechange = function() {
        if (ajaxRequest.readyState == 4) {
            var response = ajaxRequest.responseText;
            response = response.trimAll();

            var resultList = response.split('|');
            if (resultList.length > 1) {
                dhxToolbar.enableItem('btnSubmitPayment');

                loadWorkPackages();
            }

            progressOff();

        }
    };
    ajaxRequest.open("GET", url, true);
    ajaxRequest.send(null);
}


function unauthorizeWorkPackage() {
    progressOn();
    dhxToolbar.disableItem('btnAuthorize');
    dhxToolbar.disableItem('btnDontAuthorize');


    var color_success = 'green';
    var color_error = 'red';

    var url = "<c:url value="actionUnauthorizeWorkPackage.jsp"/>?packageId=${param.packageId}";
    var ajaxRequest = GetBrowserXMLHttpRequest();

    // Create a function that will receive data sent from the server
    ajaxRequest.onreadystatechange = function() {
        if (ajaxRequest.readyState == 4) {
            var response = ajaxRequest.responseText;
            response = response.trimAll();

            var resultList = response.split('|');
            if (resultList.length > 1) {
               
                loadWorkPackages();
            }

            progressOff();

        }
    };
    ajaxRequest.open("GET", url, true);
    ajaxRequest.send(null);
}

function requestWorkPackagePayment() {
//    progressOn();

    moduleProgressOn();

    dhxToolbar.disableItem('btnSubmitPayment');


    var color_success = 'green';
    var color_error = 'red';

    var url = "<c:url value="actionRequestWorkPackagePayment.jsp"/>?packageId=${param.packageId}";
    var ajaxRequest = GetBrowserXMLHttpRequest();

    // Create a function that will receive data sent from the server
    ajaxRequest.onreadystatechange = function() {
        if (ajaxRequest.readyState == 4) {
            var response = ajaxRequest.responseText;

            var resultList = response.split('|');
            if (resultList.length > 1) {
                dhxToolbar.enableItem('btnPrint');
            }

//            progressOff();
                      moduleProgressOff();
        }
    };
    ajaxRequest.open("GET", url, true);
    ajaxRequest.send(null);

    progressOff();
}

function printWorkPackage() {
    var page = '';
    page = '<c:url value="/restricted/modules/payments/pending/paymentSchedulePrint.jsp"/>?packageId=${workPackage.packageId}';


    launchWin(1000, 400, page, 1, window, true);
}


</script>

</head>

<c:set var="dateFormat" value="dd MMM yyyy"/>
<body onload="setupLayout();">
<div style="position:absolute; width:100%; height:96%; overflow:auto">
    <fieldset style="height:98%;">
        <legend>Work Package for ${workPackage.packageName}</legend>
        <div id="packageSubmissions" style="position:relative;top:5px;left:5; width:98%;height:90%;"></div>
    </fieldset>
</div>
</body>
</html>