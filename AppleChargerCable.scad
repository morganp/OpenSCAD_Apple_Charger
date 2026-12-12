
$fn=64;

union (){
  difference(){
    translate([-128,-125,0]) {
    import("obj_1_Body1.stl");
    }
    // Remove the existing cable clip
  translate([-5,-40,0]) {
    cube([10,20.5,40]);
  }
    
  }
  
  translate([-30,0,0]) {
    clip();
  }
  translate([30,10,0]) {
    rotate([00,0,180]){
      clip();
    }
  }
  
  //Back Clip
  translate([5,-23.5,0]) {
    rotate([00,0,90]){
      clip();
    }
  }
  
}

  
module clip(){
  // Base
  cube([5,10,2]);
  
  //Side of clip
  translate([-2,0,2]) {
    cube([2,10,19]);
  }
  translate([-0.5,10,1.5]) {
   rotate([90,0,0]){
      cylinder(h=10,d=3);
      translate([0.65,13.5+6,0]) {
       cylinder(h=10,d=4);
      }
    }
  }
}
  


