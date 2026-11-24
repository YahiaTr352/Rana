import 'package:blur/blur.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:photo_view/photo_view.dart';
import 'package:rana/core/style/style.dart';

class ImageZoom {
  late int imageIndex;
  RxnString image = RxnString(null);
  RxBool isPreviousButtonAvailable = RxBool(true);
  RxBool isNextButtonAvailable = RxBool(true);

  getImageIndex(String image,List<String> images){
    for(int i=0;i<images.length;i++){
      if(images[i]==image){
        imageIndex =i;
        break;
      }
    }
  }
  getPreviousImage(List<String> images){
    if(imageIndex!=0){
      image.value = images[imageIndex-1];
      imageIndex--;
      isImageLast(images);
      isImageFirst(images);
    }
  }

  getNextImage(List<String> images){
    if(imageIndex!=images.length-1){
      image.value = images[imageIndex+1];
      imageIndex++;
      isImageLast(images);
      isImageFirst(images);
    }
  }


  isImageFirst(List<String> images){
    isPreviousButtonAvailable.value = false;
    if(imageIndex==0){
      isPreviousButtonAvailable.value = true;
    }
    print('isImageFirst ${isPreviousButtonAvailable.value}');
  }

  isImageLast(List<String> images){
    isNextButtonAvailable.value = false;
    if(imageIndex==images.length-1){
      isNextButtonAvailable.value = true;
    }
    print('isImageLast ${isNextButtonAvailable.value}');
  }




  zoom(String img,List<String> images) {
    image.value = img;
    getImageIndex(img,images);
    isImageLast(images);
    isImageFirst(images);
    Get.dialog(
      WillPopScope(
      onWillPop: () async {
        Get.back();
        return false;
      },
      child: Stack(
        children: [
          Blur(
            blur: 0.5,
            blurColor: Colors.black,
            child: SizedBox(),
          ),
          Center(
            child: Obx(
              ()=> PhotoView(
                imageProvider: CachedNetworkImageProvider(
                  image.value!,
                ),
                minScale: 0.7,
                maxScale: 2.5,
                initialScale: 1.0,
             ),
            )
          ),
          PositionedDirectional(
            top: 20,
            end: 20,
            child: TextButton(
              child: Text("Close".tr,style: TextStyle(color: Colors.white,fontSize: 18),),
              onPressed: () => Get.back(),
            ),
          ),
          PositionedDirectional(
            start: 0,
            top: 100,
            bottom:100,
            child: IconButton(
              style: ButtonStyle(
                overlayColor: MaterialStateProperty.all(Colors.transparent),
              ),
              icon: Obx(
                  ()=> Icon(Icons.keyboard_arrow_right,size: 45,color: isPreviousButtonAvailable.value?AppStyle.whiteColor.withOpacity(0.5):AppStyle.whiteColor,)
              ),
              onPressed: () => getPreviousImage(images),
            ),
          ),
          PositionedDirectional(
            end: 0,
            top: 100,
            bottom: 100,
            child: IconButton(
              style: ButtonStyle(
                overlayColor: MaterialStateProperty.all(Colors.transparent),
              ),
              icon: Obx(
                  ()=> Icon(Icons.keyboard_arrow_left,size: 45,color: isNextButtonAvailable.value?AppStyle.whiteColor.withOpacity(0.5):AppStyle.whiteColor,)
              ),
              onPressed: () => getNextImage(images),
            ),
          ),
        ],
      ),
    ),
    );
  }

}
