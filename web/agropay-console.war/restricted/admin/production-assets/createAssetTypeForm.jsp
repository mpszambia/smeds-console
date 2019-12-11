<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.enums.AttributeType" %>
<%@ page import="com.ads.agropay.persistence.views.enums.Measurement" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ServicesTypeUOM" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.List" %>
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
    <!--------for the alerts-------->
    <script type="text/javascript" src="<c:url value="/javascript/sweetalert.js"/>"></script>

    <%
                List<String> dataTypes = new ArrayList<>();
                dataTypes.add(String.class.getName());
                dataTypes.add(Integer.class.getName());
                dataTypes.add(Double.class.getName());

                User currentUser = (User) session.getAttribute(User.SessionAttributeName);
                pageContext.setAttribute("uomTypes", ServicesTypeUOM.values());
                pageContext.setAttribute("Measurements", Measurement.values());
                pageContext.setAttribute("attributeTypes", AttributeType.values());
                pageContext.setAttribute("dataTypes", dataTypes);
    %>

</head>
<body onload="refreshForm();">
<div id="form1" style="position:absolute; width:100%; height:90%; overflow:auto">
    <form method="POST" action="" name="createSchemeForm" id="createSchemeForm" class="mpsform">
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
                    <label style="font-size: 12px;font-weight: bold">&nbsp;New Production Asset</label>
                    <hr width="100%" size="1" style="color:green;" align="center">
                </td>
            </tr>
            <tr>

                <td width="100%" align="top">
                    <%--this section is displayed if the vehicle already exists within the system--%>
                    <FIELDSET style="width:100%;height: 100%;  vertical-align:top">
                        <legend>Asset Type Creation Form</legend>
                        <hr width="100%" size="1" style="color:green;" align="center">
                        <table>
                            <tr>

                                <td  align="left">
                                    <div>


                                        <label for="assetTypeName">Asset Name: &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;<em><font
                                                color="red">*</font></em>
                                        </label>
                                        <input tabindex="2"
                                               class="textfield_effect"
                                               name="assetTypeName"
                                               id="assetTypeName"
                                               onfocus="highlight(event);"
                                        />

                                    </div>
                                </td>
                            </tr>
                            <tr>
                                <td  align="left">
                                    <div>
                                        <label for="uom">Unit of Measure: <em><font
                                                color="red">*</font></em>
                                        </label>
                                        <select  tabindex="2"
                                                 id="uom"
                                                 name="uom"
                                                 class="textfield_effect">
                                            <option value="">-Unit of Measure-</option>
                                            <c:forEach items="${uomTypes}" var="uomType">
                                                <option value="${uomType.type}">${uomType.readableValue}</option>
                                            </c:forEach>
                                        </select>
                                    </div>
                                </td>
                            </tr>

                            <tr>
                                <td align="left">
                                    <%----------------multi-field-wrapper----------------------%>
                                 <div class="multi-field-wrapper">
                                        <%-----------------multi-fields---------------------%>
                                      <div class="multi-fields">
                                            <%------------multi-field------------------%>
                                           <div class="multi-field">
                                                <%--------------Attribute label---------------%>
                                                <div style="float:left; width:90px;">
                                                    <label id="attributeLabel" > Attribute 1 </label>
                                                </div>
                                                <%----------------End Attribute label-----------------%>
                                                <%----------------Attribute Name----------------------%>
                                                <div style="float:left; width:150px;">
                                                    <input type="text" size="15"  name="attributeNameArray" placeholder="Name">
                                                </div>
                                                <%----------------End Attribute Name--------------------%>
                                                <%-------------attributeTypeArray select-------------------------%>
                                                <div style="float:left; width:100px;" >
                                                    <select
                                                            name="attributeTypeArray"
                                                            class="textfield_effect">
                                                        <c:forEach items="${attributeTypes}" var="attributeType">
                                                            <option value="${attributeType.type}">${attributeType.readableValue}</option>
                                                        </c:forEach>
                                                    </select>
                                                </div>

                                                <%-------------End select-------------------------%>
                                                 <%-------------attributeDataTypeArray select-------------------------%>
                                                    <div style="float:left; width:100px;" >
                                                        <select
                                                             name="attributeDataTypeArray"
                                                             class="textfield_effect">
                                                            <c:forEach items="${dataTypes}" var="dataType">
                                                             <option value="${dataType}">${dataType}</option>
                                                            </c:forEach>
                                                        </select>
                                                    </div>
                                                 <%-------------End select-------------------------%>
                                                <%-------------attributeUomArray select-------------------------%>
                                                <div style="float:left; width:100px;" >
                                                         <select  tabindex="2"
                                                                  id="attributeUomArray"
                                                                  name="attributeUomArray"
                                                                  class="textfield_effect">
                                                                  <option value="">-Attribute Uom-</option>
                                                             <c:forEach items="${Measurements}" var="Measurement">
                                                              <option value="${Measurement.type}">${Measurement.readableValue}</option>
                                                             </c:forEach>
                                                         </select>
                                                 </div>
                                                <%-------------End select-------------------------%>

                                                <button type="button" id="disabled" class="remove-field">-</button>

                                            </div>
                                            <%-----------------End multi-field----------------------%>
                                        </div>
                                        <%---------------- End multi-fields--------------------%>
                                        <button type="button" class="add-field">+</button>
                                    </div>
                                    <%-----------------End multi-field-wrapper---------------------%>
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

  function createProductionAsset() {

          var assetTypeName, uom,attributes;
          var attributeValues = [];
          var attributeTypeArray = [];
          var attributeDataTypeArray = [];
          var attributeUomArray = [];

          attributeValues = document.getElementsByName("attributeNameArray");
          attributeUomArray = document.getElementsByName("attributeUomArray");
          attributeTypeArray = document.getElementsByName("attributeTypeArray");
          attributeDataTypeArray = document.getElementsByName("attributeDataTypeArray");

          assetTypeName = document.getElementById("assetTypeName").value;
          var uomField = document.getElementById("uom");
          uom = uomField.options[uomField.selectedIndex].value;
          var arrayLength = attributeValues.length;

         var name,type,dataType,attributeUom;
         attributes = '';
         for (var i = 0; i < arrayLength; i++) {
             name = attributeValues[i].value;
             type = attributeTypeArray[i].value;
             dataType = attributeDataTypeArray[i].value;
             attributeUom = attributeUomArray[i].value;
             attributes = attributes+"|"+name+"@"+type+"@"+dataType+"@"+attributeUom;
         }

          var url = "<c:url value="actions/actionRegisterAssetType.jsp"/>";
          $.ajax({
              url: url,
              method:"POST",
              data: {assetTypeName:assetTypeName,uom:uom,attributes:attributes},
              success: function () {
                  //alert("pass");
                  parent.loadAssetsGrid();
                  parent.loadNoContext();
              },
              error: function () {
                  alert("fail");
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
                var assetTypeName, uom;
                var attributeValues = [];
                var attributeTypeArray = [];
                var attributeDataTypeArray = [];
                var attributeUomArray = [];

                attributeValues = document.getElementsByName("attributeNameArray");
                attributeUomArray = document.getElementsByName("attributeUomArray");
                attributeTypeArray = document.getElementsByName("attributeTypeArray");
                attributeDataTypeArray = document.getElementsByName("attributeDataTypeArray");

                assetTypeName = document.getElementById("assetTypeName").value;
                var uomField = document.getElementById("uom");
                uom = uomField.options[uomField.selectedIndex].value;
                var arrayLength = attributeValues.length;


                if (assetTypeName == "")
                {
                    // something is wrong
                    const Toast = Swal.mixin({
                        toast: true,
                        position: 'top',
                        confirmButtonColor: '#1B5E20',
                        showConfirmButton: true,
                        timerProgressBar: true,
                        onOpen: (toast) => {
                        toast.addEventListener('mouseenter', Swal.stopTimer)
                        toast.addEventListener('mouseleave', Swal.resumeTimer)
                    }
                })

                    Toast.fire({
                        icon: 'warning',
                        title: '<font face="verdana">Please Fill in Asset Name</font>',
                        width:500,
                    })

                    return false;
                }
                else if (uom == "")
                {
                    const Toast = Swal.mixin({
                        toast: true,
                        position: 'top',
                        confirmButtonColor: '#1B5E20',
                        showConfirmButton: true,
                        timerProgressBar: true,
                        onOpen: (toast) => {
                        toast.addEventListener('mouseenter', Swal.stopTimer)
                        toast.addEventListener('mouseleave', Swal.resumeTimer)
                    }
                })

                    Toast.fire({
                        icon: 'warning',
                        title: '<font face="verdana">Please Select UOM</font>',
                        width:500,
                    })

                    return false;
                }

                var attrCheck = validateInputArray(attributeValues,"Attribute Name");
                if (attrCheck !== 0) {
                    return false;
                }
                var attrUOMCheck = validateInputArray(attributeUomArray,"Attribute UOM");
                if (attrUOMCheck !== 0) {
                    return false;
                }

                /*End: Attribute Name Validation*/
                function validateInputArray(input,name) {
                    var emptyLine = "Please Fill in : ";
                    var errorNum = 0;
                    for (var id = 0; id < input.length;id++){
                        if (input[id].value === ""){
                            var inde = id+1;
                            if (errorNum === 0){
                                emptyLine = emptyLine.concat(name+": "+inde);
                            } else {
                                emptyLine = emptyLine.concat(" and "+name+": "+inde);
                            }
                            errorNum = errorNum+1;
                        }
                    }
                    if (errorNum !== 0){

                        const Toast = Swal.mixin({
                            toast: true,
                            position: 'top',
                            confirmButtonColor: '#1B5E20',
                            showConfirmButton: true,
                            timerProgressBar: true,
                            onOpen: (toast) => {
                            toast.addEventListener('mouseenter', Swal.stopTimer)
                            toast.addEventListener('mouseleave', Swal.resumeTimer)
                        }
                    })

                        Toast.fire({
                            icon: 'warning',
                            title: ''+emptyLine,
                            height:500,
                            width:500,
                        })

                    }
                    return errorNum;
                }
                createProductionAsset();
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