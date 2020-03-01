<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<html>
<head>
    <title></title>
    <style type="text/css">BODY {
        border: 0;
        margin: 0;
        cursor: default;
    }</style>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/util.js"/>"></script>
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">

    <script type="text/javascript" src="http://ajax.googleapis.com/ajax/libs/jquery/1.9.1/jquery.js"></script>
    <script type="text/javascript" src="<c:url value="/javascript/ajaxDynamic.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/windows/codebase"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/submission.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/gen_Validatorv31.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/ajax-script.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>

    <%
        User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    %>

</head>
<body onload="refreshForm();">
<div id="form1" style="position:absolute; width:100%; height:90%; overflow:auto">
    <form method="POST" action="" name="createSaccoGroupForm" id="createSaccoGroupForm" class="mpsform">
        <sql:setDataSource dataSource="jdbc/ads"/>
        <input type="hidden" name="attributes" id="attributes" value=""/>
        <c:set var="iFrameSrc" value="/html/blank.html"/>
        <iframe name="codeframe" src="<c:url value="${iFrameSrc}" />"
                style="position: absolute; top: 0; left: 0; width: 0; height: 0; display:none"></iframe>
        <%--start form here--%>
        <%--place toolbar here--%>
        <div id="mainToolBarObj"></div>
        <div id="toolBarObj"></div>
        <table width="90%">
            <tr>
                <td colspan="2">&nbsp;</td>
            </tr>
            <tr>
                <td colspan="2">
                    <label style="font-size: 12px;font-weight: bold">&nbsp;New Sacco Group</label>
                    <hr width="100%" size="1" style="color:green;" align="center">
                </td>
            </tr>
            <tr>

                <td width="100%" align="top">
                    <%--this section is displayed if the vehicle already exists within the system--%>
                    <FIELDSET style="width:100%;height: 100%;  vertical-align:top">
                        <legend>Sacco Group  Creation Form</legend>
                        <hr width="100%" size="1" style="color:green;" align="center">
                        <table>
                            <tr>
                                <td  align="left">
                                    <div>
                                        <label for="saccoGroupName">Group Name: &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;<em><font
                                                color="red">*</font></em>
                                        </label>
                                        <input tabindex="2"
                                               class="textfield_effect"
                                               name="saccoGroupName"
                                               id="saccoGroupName"
                                               onfocus="highlight(event);"
                                        />
                                    </div>
                                </td>
                            </tr>

                            <tr>
                                <td  align="left">
                                    <div>
                                        <label for="shareValue">Share Value: &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;<em><font
                                                color="red">*</font></em>
                                        </label>
                                        <input tabindex="2"
                                               class="textfield_effect"
                                               name="shareValue"
                                               id="shareValue"
                                               onfocus="highlight(event);"
                                        />
                                    </div>
                                </td>
                            </tr>


                            <tr>
                                <td  align="left">
                                    <div>
                                        <label for="saccoGroupLocation">Group Location: &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;<em><font color="red">*</font></em>
                                        </label>
                                        <sql:query var="locationData">
                                            select l.locationId, l.locationName, o.organizationName from locations l, organizations o where l.parentOrganizationId = o.organizationId ORDER BY organizationName ASC
                                        </sql:query>
                                        <select id="saccoGroupLocation"
                                                name="saccoGroupLocation"
                                                size="1"
                                                tabindex="2">
                                            <option value="-1">-Select Location-</option>
                                            <c:forEach items="${locationData.rows}" var="data">
                                                <option value="${data.locationId}" >${data.organizationName}, ${data.locationName}</option>
                                            </c:forEach>
                                        </select>

                                    </div>
                                </td>
                            </tr>


                        </table>
                        <hr width="100%" size="1" style="color:green;" align="center">

                    </FIELDSET>
                </td>
            </tr>
        </table>
    </form>
</div>

</body>
<script>



    
    function createSaccoGroup() {

        var saccoGroupName, saccoGroupLocation,shareValue;

        saccoGroupName = document.getElementById("saccoGroupName").value;
        shareValue = document.getElementById("shareValue").value;
        var location = document.getElementById("saccoGroupLocation");
        saccoGroupLocation = location.options[location.selectedIndex].value;

        var url = "<c:url value="actions/actionRegisterSaccoGroup.jsp"/>";
        $.ajax({
            url: url,
            method:"POST",
            data: {saccoGroupName:saccoGroupName,saccoGroupLocation:saccoGroupLocation,shareValue:shareValue},
            success: function () {
                parent.refreshModule();
            },
            error: function () {
                alert("An error occurred creating this group.");
            }
        });

    }


    function  reloadHolder(holderId){
        parent.reloadHolder(holderId);

    }



    function isBlank(str) {
        return (!str || /^\s*$/.test(str));
    }

    function isEmpty(str) {
        return (!str || 0 === str.length);
    }



    function containsData(data) {

        if (typeof data !== 'object') {
            if (!!data) {
                return false;
            } else {
                return true;
            }
        } else {
            return true;
        }

    }


    function onButtonClick(buttonId) {
        if (buttonId === 'btnCancel') {
            parent.loadModuleContext();
        } else if (buttonId === 'btnSave') {

            /*--------------------------Input-Validation------------------------------------*/
            var saccoGroupName, saccoGroupLocation;


            saccoGroupName = document.getElementById("saccoGroupName").value;
            var uomField = document.getElementById("saccoGroupLocation");
            saccoGroupLocation = uomField.options[uomField.selectedIndex].value;



            if (saccoGroupName === "")
            {
                // something is wrong
                 alert('Please Fill in Group Name');
                return false;
            }
            else if (saccoGroupLocation === "")
            {
                // something else is wrong
                alert('Please Select Location');
                return false;
            }

            createSaccoGroup();

            /*--------------------------End Input-Validation---------------------------------------*/

        }
    }




    function setupToolBar(toolbar) {

        toolbar.setIconsPath("<c:url value="/images/icons/" />");
        toolbar.addButton('btnSave', 0, "Save", "save.png", "save.png");
        toolbar.setItemToolTip('btnSave', 'Save new AssetType');
        toolbar.addSeparator("sep", 1);

        toolbar.addButton('btnCancel', 4, "Close", "button_cancel.gif", "button_cancel.gif");
        toolbar.setItemToolTip('btnCancel', 'Close this window');
        toolbar.attachEvent("onClick", onButtonClick);

        return true;
    }

    function hideToolBarItem(itemId) {
        toolbar.hideItem(itemId);
    }

    function showToolBarItem(itemId) {
        toolbar.showItem(itemId);
    }




    $('.multi-field-wrapper').each(function() {
        var count = 2;
        var $wrapper = $('.multi-fields', this);
        $(".add-field", $(this)).click(function(e) {
            document.getElementById("attributeLabel").innerHTML = "Attribute "+count;
            $('.attribute');
            $('.multi-field:first-child', $wrapper).clone(true).appendTo($wrapper).find('input','select').val('').focus();
            document.getElementById("attributeLabel").innerHTML = "Attribute 1";
            count++;
        });
        $('.multi-field .remove-field', $wrapper).click(function() {
            if ($('.multi-field', $wrapper).length > 1){
                $(this).parent('.multi-field').remove();
                document.getElementById("attributeLabel").innerHTML = "Attribute 1";
                count--;
            }else
            if ($('.multi-field', $wrapper).length < 1)
                $('.multi-field .remove-field', $wrapper).disabled;
        });
    });



    var frmValidator;
    var toolbar = new dhtmlXToolbarObject("toolBarObj");
    setupToolBar(toolbar);



</script>
</html>