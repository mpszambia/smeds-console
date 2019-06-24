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
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    long userId = currentUser.getUserId();
    pageContext.setAttribute("input",input);
    pageContext.setAttribute("url",url);
    pageContext.setAttribute("userId",userId);
    pageContext.setAttribute("url",url);
    pageContext.setAttribute("type", ImageType.PRODUCT.getType());
    pageContext.setAttribute("fileName", input.getInputId()+"-file.png");
    pageContext.setAttribute("url",url);
%>
<head>
    <title></title>
         <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
                 <link rel=stylesheet href="<c:url value="/javascript/cropper.min.css"/>" type="text/css">
                 <script type="text/javascript" src="<c:url value="/javascript/jquery.min.js"/>"></script>
                 <script type="text/javascript" src="<c:url value="/javascript/cropper.min.js"/>"></script>
                 <script type="text/javascript" src="<c:url value="/javascript/cropper.js"/>"></script>
    <style type="text/css">
    BODY {
        border: 0;
        margin: 0;
        cursor: default;
    }
   </style>


</head>
<body onload="refreshForm();">
<div id="form1" style="position:absolute; width:100%; height:90%; overflow:auto">

        <div class="image-editor">
             <input type="file" name="image-data" id="image" onchange="readURL(this);"/>
             <input type="hidden" id="fileName" name="fileName" value="${fileName}" class="hidden-image-data" />
             <input type="hidden" id="type" name="type" value="${type}" size="50"  />
             <input type="hidden" id="entityId" name="entityId" value="${input.inputId}" size="50"  />
             <input type="hidden" id="createdBy" name="createdBy" value="${userId}" size="50" />
             <div class="image_container" style="width: 250px;  height: 250px;">
                <img id="imageToCrop" src="#" style="width: 150px;" alt="Image To Crop Goes Here" />
                <button id="crop_button">Crop And Upload</button>
            </div>
       </div><br>
       <hr>
       <h1>Cropped Image</h1>
      <div id="cropped_result"  style="width: 250px;  height: 250px;"> </div>



</div>

</body>
<script>

                               function readURL(input) {
                                if (input.files && input.files[0]) {
                                    var reader = new FileReader();
                                    reader.onload = function (e) {
                                        $('#imageToCrop').attr('src', e.target.result)
                                    };
                                    reader.readAsDataURL(input.files[0]);
                                    setTimeout(initCropper, 1000);
                                }
                               }
                                function initCropper(){
                                    var image = document.getElementById('imageToCrop');

                                    var cropper = new Cropper(image, {
                                      aspectRatio: 1 / 1,
                                        movable: false,
                                        scalable: false,
                                        zoomable: false,
                                        zoomOnTouch: false,
                                        zoomOnWheel: false,
                                        imageSmoothingEnabled: true,
                                        imageSmoothingQuality: 'high',
                                        toggleDragModeOnDblclick: false,
                                        minCropBoxWidth: 100,
                                        minCropBoxHeight: 100,
                                        cropBoxResizable: false,
                                        dragMode: 'move',
                                        viewMode: 0,
                                        crop: function(e) {
                                        console.log(e.detail.x);
                                        console.log(e.detail.y);
                                      }
                                    });

                                // On crop button clicked
                                  document.getElementById('crop_button').addEventListener('click', function(){

                                    var imgurl =  cropper.getCroppedCanvas().toDataURL();
                                    var img = document.createElement("img");
                                    img.src = imgurl;
                                    document.getElementById("cropped_result").appendChild(img);


                                  cropper.getCroppedCanvas().toBlob(function (blob) {

                                   var fileName = document.getElementById("fileName").value;
                                   var type = document.getElementById("type").value;
                                   var entityId = document.getElementById("entityId").value;
                                   var createdBy = document.getElementById("createdBy").value;

                                   //alert("fileName="+fileName+"type="+type+"entityId"+entityId+"createdBy="+createdBy);

                                    var formData = new FormData();
                                    formData.append('uploadedFile', blob);
                                    formData.append('fileName', fileName);
                                    formData.append('type', type);
                                    formData.append('entityId', entityId);
                                    formData.append('createdBy', createdBy);
                                    // Use `jQuery.ajax` method
                                    $.ajax({
                                      url: "${url}",
                                      method: "POST",
                                      enctype: 'multipart/form-data',
                                      data: formData,
                                      processData: false,
                                      contentType: false,
                                      success: function () {

                                      window.close();
                                      },
                                      error: function () {


                                          console.log('Upload error');
                                      }
                                    });
                              });



        })
    }
</script>
</html>

