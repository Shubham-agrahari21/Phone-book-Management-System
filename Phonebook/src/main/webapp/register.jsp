<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head >
<meta charset="UTF-8">
<title>Insert title here</title>
<%@include file="component/allCss.jsp" %>
</head>
<body style="background_color: #33ff43;">
<%@include file="component/navabr.jsp" %>
<div class="conatiner-fluid">
<div class ="row p-2">
<div class="col-md-6 offset-md-3">
<div class="card">
<div class ="card-body">
<h4 class="text-center text-success">Register Page</h4>
<% String sucssMsg= (String) session.getAttribute("sucssMsg");
   String errorMsg= (String) session.getAttribute("errorMsg");

if(sucssMsg!=null)
{ 
%>
   <p class="text-success text-center" ><%=sucssMsg %></p>
<% 
 session.removeAttribute("sucssMsg");
}
if(errorMsg!=null)
{ 
%>
   <p class="text-danger text-center" ><%=errorMsg %></p>
    
<%
session.removeAttribute("errorMsg");
}




%>



 <form  action = "register" method = "post" >
     
      <div class="form-group">
    <label for="exampleInput name">Enter Name</label>
    <input name="name" type="text" class="form-control" id="exampleInputname" aria-describedby="nameHelp" placeholder="Enter name">
   
  </div>
       
 
 
  <div class="form-group">
    <label for="exampleInputEmail1">Email address</label>
    <input name="email" type="email" class="form-control" id="exampleInputEmail1" aria-describedby="emailHelp">
   
  </div>
  <div class="form-group">
    <label for="exampleInputPassword1">Password</label>
    <input name="password" type="password" class="form-control" id="exampleInputPassword1">
    <div class="text-center mt-2"> 
     <button type="submit" class="btn btn-primary">Register</button>
     </div>
 
</form>

</div>


</div>

</div>

</div>

</div>
<div style="margin-top:100px">


</div>
</body>
</html>