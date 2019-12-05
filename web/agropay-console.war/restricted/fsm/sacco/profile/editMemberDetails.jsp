<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jstl/sql" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <title>Saco</title>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta http-equiv="X-UA-Compatible" content="IE=edge"/>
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
        if (resizable)
    dhtmlxWin.allowResize();
        else
        dhtmlxWin.denyResize();
    }



    function closeWindow()
    {
        dhtmlxWin.close();
    }

    </script>



      </head>


        <body bgcolor="#FFFFFF" text="#000000" background="<c:url value="/images/body_fill.gif"/>" leftmargin="0" topmargin="0"
    marginwidth="0" marginheight="0">
                                    <form action="" method="post" name="form1" id="myForm">
                                                                                          <sql:setDataSource dataSource="jdbc/ads"/>
                                                                                          <input type="hidden" name="id" id="id" value="<c:out value="${param.id}"/>">

                                                                                                                                                                     <div id="toolBarObj"></div>


                                                                                                                                                                                            <table class="controlbox" width="100%">

                                                                                                                                                                                                                                  <tr>
                                                                                                                                                                                                                                  <td>
                                                                                                                                                                                                                                  <FIELDSET>
                                                                                                                                                                                                                                  <LEGEND>Edit Nrc Details:</LEGEND>
                                                                                                                                                                                                                                                             <table class="fieldbox" width="100%" cellspacing="4">

                                                                                                                                                                                                                                                                                                                 <tr>
                                                                                                                                                                                                                                                                                                                 <td width="32%" align="right">
                                                                                                                                                                                                                                                                                                                                              <label for="firstname"><font size="1" face="Tahoma">ID Number  :<em><font
                                                                                                                                                                                                                                                                                                                                                                                                 color="red">*</font></em></font></label>
                                                                                                                                                                                                                                                                                                                                                                                                                                   </td>
                                                                                                                                                                                                                                                                                                                                                                                                                                     <td width="68%">
                                                                                                                                                                                                                                                                                                                                                                                                                                                    <input class="textfield_effect" type="text" id="idNumber" name="idNumber" size="30"
    value="<c:out value="${customerData.kycData.nrcNumber}"/>" maxlength="50">
                                                                             </td>
                                                                               </tr>
                                                                                 <tr>
                                                                                 <td width="32%" align="right">
                                                                                                              <label for="firstname"><font size="1" face="Tahoma">First Name :<em><font
                                                                                                                                                                 color="red">*</font></em></font></label>
                                                                                                                                                                                                   </td>
                                                                                                                                                                                                     <td width="68%">
                                                                                                                                                                                                                    <input class="textfield_effect" type="text" id="firstName" name="firstName" size="30"
    value="<c:out value="${customerData.kycData.firstName}"/>" maxlength="50">
                                                                             </td>
                                                                               </tr>
                                                                                 <tr>
                                                                                 <td width="32%" align="right">
                                                                                                              <label for="surname"><font size="1" face="Tahoma">Middle:<em><font
                                                                                                                                                               color="red">*</font></em></font></label>
                                                                                                                                                                                                 </td>
                                                                                                                                                                                                   <td width="68%">
                                                                                                                                                                                                                  <input class="textfield_effect" type="text" id="middleName" name="middleName" size="30"
    value="<c:out value="${customerData.kycData.middleName}"/>" maxlength="50">
                                                                              </tr>
                                                                                <tr>
                                                                                <td width="32%" align="right">
                                                                                                             <label for="surname"><font size="1" face="Tahoma">Last Name:<em><font
                                                                                                                                                              color="red">*</font></em></font></label>
                                                                                                                                                                                                </td>
                                                                                                                                                                                                  <td width="68%">
<input class="textfield_effect" type="text" id="lastName" name="lastName" size="30"
value="<c:out value="${customerData.kycData.lastName}"/>"  maxlength="50">
</tr>

<tr>
<td width="32%" align="right">
<label for="surname"><font size="1" face="Tahoma">Date Of Birth:<em><font color="red">*</font></em></font></label>
</td>
<td width="68%">
<input class="textfield_effect" type="date" id="dob" name="dob" size="30" value="${customerData.kycData.dob}"/>
</tr>

<tr>
<td width="32%" align="right">
<label for="surname"><font size="1" face="Tahoma">Gender:<em><font
color="red">*</font></em></font></label>
</td>
<td width="68%">
<input class="textfield_effect" type="text" id="gender" name="gender" size="30"
value="<c:out value="${customerData.kycData.gender}"/>"  maxlength="50">
</tr>


</table>
</FIELDSET>
</td>
</tr>
</table>



</form>
</body>
<script>


function ProcessForm(){

        var nrcNumber1 = document.getElementById("idNumber").value;
        var firstName1 = document.getElementById("firstName").value;
        var lastName1 = document.getElementById("lastName").value;
        var middleName1 = document.getElementById("middleName").value;
        var dob1 = document.getElementById("dob").value;
        var gender1 = document.getElementById("gender").value;


        var formData = new FormData();

        formData.append('idNumber', nrcNumber1);
        formData.append('firstName', firstName1);
        formData.append('lastName', lastName1);
        formData.append('middleName', middleName1);
        formData.append('dob', dob1);
        formData.append('gender', gender1);

        console.log("Monkey :"+formData);

        var  saveEditHolderDetailsUrl= "<c:url value="/save/${customerData.kycData.nrcNumber}" />";
    //console.log("Monkey Link :"+saveEditHolderDetailsUrl);
        console.log("Data: nrc="+nrcNumber1+" fn="+firstName1+" mn="+middleName1+" ln="+lastName1+" dob="+dob1+" gen="+gender1);
    // Use `jQuery.ajax` method
                         $.ajax({
    url: saveEditHolderDetailsUrl,
    method: "POST",
    enctype: 'multipart/form-data',
    data: formData,
    processData: false,
    contentType: false,
    success: function () {
        var holderId = document.getElementById("idNumber").value;
    reloadHolder(holderId);
    },
    error: function () {
    alert("fail");

    }
    });


    }


    function  reloadHolder(holderId){
        parent.reloadHolder(holderId);

    }




    function setupToolBar(toolbar)
    {
        toolbar.setIconsPath("<c:url value="/images/icons/" />");
        toolbar.addButton('btnSave', 0, "Save", "save.gif", null);
        toolbar.setItemToolTip('btnSave', 'Search for a transfer');
        toolbar.addSeparator("sep", 1);
        toolbar.addButton('btnCancel', 2, "Cancel", "close.gif", null);
        toolbar.setItemToolTip('btnCancel', 'Cancel search');
        toolbar.attachEvent("onClick", onButtonClick);
        return true;
    }

    function hideToolBarItem(itemId) {
        toolbar.hideItem(itemId);
    }

    function showToolBarItem(itemId) {
        toolbar.showItem(itemId);
    }

    function reloadUser(Id)
    {
        parent.reloadUser(Id);
    }

    function onButtonClick(buttonId)
    {
    if (buttonId == 'btnSave')
    {
    ProcessForm();
    }
    else if (buttonId == 'btnCancel')
    {
        parent.closeWindow();
    }
    }



    var toolbar = new dhtmlXToolbarObject("toolBarObj");
    setupToolBar(toolbar);

    </script>

      </html>