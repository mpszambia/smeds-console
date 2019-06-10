<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.enums.AttributeType" %>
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

    <%
        User currentUser = (User) session.getAttribute(User.SessionAttributeName);
        List<String> dataTypes = new ArrayList<>();
                dataTypes.add(String.class.getName());
                dataTypes.add(Integer.class.getName());
                dataTypes.add(Double.class.getName());

        pageContext.setAttribute("uomTypes", ServicesTypeUOM.values());
        pageContext.setAttribute("attributeTypes", AttributeType.values());
        pageContext.setAttribute("uomTypes", ServicesTypeUOM.values());
        pageContext.setAttribute("dataTypes", dataTypes);
        String id = request.getParameter("assetId");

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
                <c:set var = "assetId" value = "${param.assetId}"/>

               <sql:query var="editData" >
                    SELECT  pat.assetTypeId,pat.assetTypeName,paa.dataType,paa.attributeUom, paa.assetTypeId,paa.attributeName,paa.attributeType
                     FROM production_asset_types AS pat , production_asset_attributes AS paa
                     WHERE paa.assetTypeId = pat.assetTypeId
                     AND paa.assetId = -1
                     AND paa.assetTypeId =?

                     <sql:param value = "${assetId}" />
               </sql:query>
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
                                        <c:forEach items="${editData.rows}" var="editDatas" >
                                               value="<c:out value="${editDatas.assetTypeName}" />"
                                               class="textfield_effect"
                                               name="assetTypeName"
                                               id="assetTypeName"
                                               onfocus="highlight(event);"
                                                </c:forEach>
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

                                <div class="clonable-block" data-toggle="cloner">
                                        <div class="clonable" data-ss="1">
                                            <%--------------- Attribute label-----------------%>
                                           <div style="float:left; width:90px;">
                                                <label id="attributeLabel"  > Attribute <span class="clonable-increment-html">#1</span> </label>
                                            </div>
                                            <%----------------End Attribute label-----------------%>
                                            <%----------------Attribute Name----------------------%>
                                            <div style="float:left; width:150px;">
                                                <input type="text" size="15"  name="attributeArray"  placeholder="Name">
                                            </div>
                                            <%----------------End Attribute Name--------------------%>
                                            <%-------------select for dataType-------------------------%>
                                            <div style="float:left; width:100px;" >
                                                <select
                                                        name="typeArray"
                                                        class="textfield_effect">
                                                    <c:forEach items="${attributeTypes}" var="attributeType">
                                                        <option value="${attributeType.type}">${attributeType.readableValue}</option>
                                                    </c:forEach>
                                                </select>
                                            </div>
                                             <div style="float:left; width:100px;" >
                                                 <select
                                                    name="dataType"
                                                    class="textfield_effect">
                                                   <c:forEach items="${dataTypes}" var="dataType">
                                                    <option value="${dataType}">${dataType}</option>
                                                   </c:forEach>
                                                 </select>
                                             </div>
                                            <%-------------end of select for dataType-------------------------%>
                                            <%----------------End Attribute label-----------------%>
                                            <div style="float:left; width:100px;" >
                                            <!-- attr -->
                                               <div class="clonable-block" data-toggle="cloner">
                                                   <div class="clonable form-group row" data-clone-number="1">

                                               <div style="float:left; width:150px;">

                                                    <div class="col-sm-9">
                                                       <select  tabindex="2"
                                                                id="attributeuom"
                                                                name="attributeuom"
                                                                class="textfield_effect">
                                                           <option value="">-Unit of Measure-</option>
                                                           <c:forEach items="${uomTypes}" var="uomType">
                                                               <option value="${uomType.type}">${uomType.readableValue}</option>
                                                           </c:forEach>
                                                       </select>
                                                      </div>

                                                 </div>

                                                       <div class="col-sm-0">
                                                           <label id="attributeLabel"  > Uom <span class="clonable-increment-html">#1</span> </label>
                                                           <label   > &nbsp; &nbsp; &nbsp; &nbsp;&nbsp;<span class="clonable-increment-html"></span> </label>
                                                           <button type="button" class="btn btn-danger clonable-button-close">-</button>
                                                           <hr>
                                                       </div>

                                                   </div>

                                                 <div style="float:left; width:100px;">
                                                   <button id="sad" class="clonable-button-add btn btn-default" type="button">+</button><br>
                                                  </div>
                                               </div>
                                               <!-- end attr -->
                                           </div>
                                            <div class="row">
                                                <div class="col-sm-2">
                                                    <button type="button" class="btn btn-danger clonable-button-close">Delete Attribute</button>
                                                </div>
                                            </div>
                                            <hr>
                                        </div>

                                        <button id="hap" class="clonable-button-add btn btn-primary" type="button">Add Attribute</button>

                                    </div>

                                </div>


                                </td>
                            </tr>
                        </table>
                         <hr width="100%" size="1" style="color:green;" align="center">
                          <table>
                          <tr>
                                          <td colspan="2">&nbsp;</td>
                                      </tr>
                                      <tr>
                                          <td colspan="2">
                                              <label style="font-size: 12px;font-weight: bold">&nbsp;Existing Production Asset Attributes</label>
                                              <hr width="100%" size="1" style="color:green;" align="center">
                                          </td>
                                      </tr>
                             <tr>

                                   <td  align="left">


                                      <%----------------multi-field-wrapper----------------------%>
                              <div class="multi-field-wrapper">

                                  <%-----------------multi-fields---------------------%>
                                  <div class="multi-fields">
                                  <c:forEach items="${editData.rows}" var="editDatas">
                                      <%------------multi-field------------------%>
                                      <div class="multi-field">
                                          <%--------------Attribute label---------------%>
                                          <div style="float:left; width:90px;">
                                              <label id="attributeLabel" > Attribute  </label>
                                          </div>
                                          <%----------------End Attribute label-----------------%>
                                          <%----------------Attribute Name----------------------%>
                                          <div style="float:left; width:150px;">
                                              <input type="text" size="15"  name="attributeArray" value="<c:out value="${editDatas.attributeName}" />" placeholder="Name">
                                          </div>
                                          <%----------------End Attribute Name--------------------%>
                                          <%-------------select-------------------------%>
                                          <div style="float:left; width:100px;" >
                                           <input type="text" size="15"  name="typeArray" value="<c:out value="${editDatas.attributeType}" />" placeholder="Name">

                                          </div>

                                          <div style="float:left; width:100px;" >
                                             <input type="text" size="15"  name="dataType" value="<c:out value="${editDatas.dataType}" />" placeholder="data type">

                                          </div>

                                          <div style="float:left; width:100px;" >
                                               <input type="text" size="15"  name="attributeUom1" value="<c:out value="${editDatas.attributeUom}" />" placeholder="Attribute Uom">

                                          </div>

                                          <%-------------End select-------------------------%>

                                          <button type="button" id="disabled" class="remove-field">-</button>

                                      </div>
                                      <%-----------------End multi-field----------------------%>
                                       </c:forEach>
                                  </div>

                                  <%---------------- End multi-fields--------------------%>

                              </div>

                              <%-----------------End multi-field-wrapper---------------------%>

                                   </td>
                           </tr>
                           </table>
                    </FIELDSET>
                </td>
            </tr>
        </table>
    </form>
</div>

</body>
<script type="text/javascript" src="<c:url value="/javascript/jquery.cloner.min.js"/>"></script>
<script>


    function createProductionAsset() {
        var assetTypeName, uom,attributes,attributeUom,attributeUom1;
                var attributeValues = [];
                var typeArray = [];
                var dataTypeArray = [];
                var attributeUomArray = [];


                attributeValues = document.getElementsByName("attributeArray");
                attributeUomValues = document.getElementsByName("attributeuom");
                typeArray = document.getElementsByName("typeArray");
                dataTypeArray = document.getElementsByName("dataType");
                attributeUom1 = document.getElementsByName("attributeUom1").value;



                assetTypeName = document.getElementById("assetTypeName").value;
                var uomField = document.getElementById("uom");
                uom = uomField.options[uomField.selectedIndex].value;
                var arrayLength = attributeValues.length;
                var uomArrayLength = attributeUomValues.length;

               var attributeUomName;
               attributeUom ='';
               for (var h = 0; h < uomArrayLength; h++){
               attributeUomName = attributeUomValues[h].value;
               attributeUom = attributeUom+"@"+attributeUomName;
               }

                var name,type,dataType;
                attributes = '';

                for (var i = 0; i < arrayLength; i++) {
                    alert("hello");
                    name = attributeValues[i].value;
                    type = typeArray[i].value;
                    dataType = dataTypeArray[i].value;
                    attributes = attributes+"|"+name+"@"+type+"@"+dataType+"@"+attributeUom1;
                }
                var url = "<c:url value="actions/actionRegisterAssetType.jsp"/>?assetTypeName=" + assetTypeName + "&uom="+uom+"&attributes="+attributes+"&attributeUom=|"+attributeUom;
                alert(url);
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
                        parent.loadAssetsGrid();
                        parent.loadNoContext();
                    } else {
                        //not successful with update, notify user
                        alert(resultList[1]);
                    }
                }
            }
        };
        ajaxRequest.open("GET", url, true);
        ajaxRequest.send(null);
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
            createProductionAsset();
        }
    }



    function setupToolBar(toolbar) {

        toolbar.setIconsPath("<c:url value="/images/icons/" />");
        toolbar.addButton('btnSave', 0, "Save", "save.png", "save.png");
        toolbar.setItemToolTip('btnSave', 'Save new scheme');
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