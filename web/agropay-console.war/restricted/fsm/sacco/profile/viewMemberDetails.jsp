<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <title>E-KYC</title>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta http-equiv="X-UA-Compatible" content="IE=edge"/>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlx.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/layout/codebase/skins/dhtmlxlayout_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">

    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/datagrid/codebase/skins/dhtmlxgrid_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn_bricks.css"/>">


    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcommon.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>

    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_group.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>

    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcontainer.js"/>"></script>

    <style>
        .findercontexttable {
            border-left: 10px #F7F7FF solid;
            border-top: 5px #F7F7FF solid;
            border-bottom: 5px #F7F7FF solid;
            background-color: #F7F7FF;
        }
        .findercontexttableborder {
            border: 1px solid #9CBEE7;
        }
    </style>
    <script>
        var dhtmlxWin,dhxWins;
        function launchDHXWindow(w, h, srcURL, resizable, title) {
            dhxWins = new dhtmlXWindows();
            dhtmlxWin = dhxWins.createWindow("launchWinDialog", 0, 0, w, h);
            dhtmlxWin.attachURL(srcURL);
            dhtmlxWin.setText(title);
            dhtmlxWin.button("park").hide();
            dhtmlxWin.centerOnScreen();
            dhtmlxWin.isMovable();
            dhtmlxWin.denyMove();
            if (resizable)
                dhtmlxWin.allowResize();
            else
                dhtmlxWin.denyResize();
        }

        function reloadHolder(holdId){
            parent.reloadHolder(holdId);
        }

        function reloadHolderGrid(){
            parent.reloadHolderGrid();
        }

        function closeWindow(){
            dhtmlxWin.close();
        }

    </script>
</head>
<body style="cursor:default" leftmargin="8" topmargin="8" marginwidth="0" marginheight="0" >
<div id="oFilterDIV" style="position:relative; top:0; left:0; width:100%; padding:2px; font:bold 8pt arial; color:black;filter:progid:DXImageTransform.Microsoft.Gradient(GradientType=1, StartColorStr='#FFFFFF', EndColorStr='#9CBEE7')">
    Holder Information
</div>
<table id=ViewUserBox1 class="findercontexttableborder" width="100%" border="0" cellspacing="0" cellpadding="4">
    <tr>
        <td >
            <table class="findercontexttable" width="100%" border="0" cellspacing="0" cellpadding="4">
                <div style="width: 1000px; height: 600px;">
                    <div style="float: left; width: 200px;">
                        <div class="card" id="card">
                            <img class="card-image-top" id="card-image-top" src="" width="200" height="200" alt="Card image cap">
                            <div class="card-body">
                                <h8 class="card-title">Number: </h8>
                                <br>
                                <h8 class="card-title">First Name: </h8>
                                <br>
                                <h8 class="card-title">Middle Name: </h8>
                                <br>
                                <h8 class="card-title">Last Name: </h8>
                                <br>
                                <h8 class="card-title">Date Of Birth: </h8>
                                <br>
                                <h8 class="card-title">Gender: </h8>
                                <br>
                            </div>
                        </div>
                    </div>
                    <div style="float: right; width: 350px; height: 450px;">
                        <img class="card-image-top" id="card-image-top" src="" width="450" height="270" alt="Card image cap">
                        <img class="card-image-top" id="card-image-top" src="" width="450" height="270" alt="Card image cap">
                    </div>
                </div>
            </table>
        </td>
    </tr>
</table>
<div id="adminTasks" class="adminTasks">
    <form action="" id="adminTasksForm">
        <table style="cursor: hand;" onClick="toggle('ViewUserBox1');" width="100%" border="0" cellspacing="0"
               cellpadding="0">
            <tr>
                <td width="100%">
                    <div id="oFilterDIV" style="position:relative; top:0; left:0; width:100%; padding:2px; font:bold 8pt arial; color:black;filter:progid:DXImageTransform.Microsoft.Gradient(GradientType=1, StartColorStr='#9CBEE7', EndColorStr='#9CBEE7')">
                        Administrative Tasks
                    </div>
                </td>
                <td bgcolor="#9CBEE7">
                    <img style="position: relative; top: 2;"src="<c:url value="/images/icons/toggle.gif"/>"width="17" height="18">
                </td>
            </tr>
        </table>
        <table id=ViewUserBox1 class="findercontexttableborder" width="100%" border="0" cellspacing="0" cellpadding="0">
            <tr>
                <td>
                    <table class="findercontexttable" width="100%" border="0" cellspacing="0" cellpadding="2">
                        <tr>
                            <td style="border-right: 1px #9CBEE7 solid;" width=20>
                                <img src="<c:url value="/images/icons/window_edit.gif"/>" width="16" height="16">
                            </td>
                            <td>
                                &nbsp;<a onclick="launchDHXWindow(400, 400, '<c:url value="editMemberDetails.jsp"/>${memberList.nrcNumber}', 0, 'Edit Member Details');" title="Edit/view the Nrc details information.">Edit Member Details</a>
                            </td>
                        </tr>
                        <tr>
                            <td style="border-right: 1px #9CBEE7 solid;" width=20>
                                <img src="<c:url value="/images/icons/user1_delete.gif"/>" width="16" height="16">
                            </td>
                            <td>
                                &nbsp;<a onclick="launchDHXWindow(250, 100, '<c:url value="/home/actionDeleteHolder/"/>${memberList.nrcNumber}', 0, 'Delete Record');" title="Delete NRC Record">Delete Record</a>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
    </form>
</div>
</body>
</html>