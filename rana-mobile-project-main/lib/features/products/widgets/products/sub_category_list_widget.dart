import 'package:rana/core/style/decorations.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/cached_image_widget.dart';
import 'package:rana/core/widgets/skeleton_widget.dart';
import 'package:rana/features/nav_bar_pages/home/models/category_model.dart';
import 'package:flutter/material.dart';


class SubCategoryListWidget extends StatelessWidget {
  final bool isLoading;
  final List<CategoryModel> categories;
  final Function(int) onTap;
  final int selectedCategory;
  const SubCategoryListWidget({required this.isLoading,required this.categories,required this.onTap,required this.selectedCategory});



  @override
  Widget build(BuildContext context) {
    return Visibility(
      visible: isLoading||categories.isNotEmpty,
      child: SizedBox(
          height: 40,
          width: double.infinity,
          child: ListView.separated(
            padding: EdgeInsets.symmetric(horizontal: 20),
            scrollDirection: Axis.horizontal,
            itemCount: isLoading?5:categories.length,
            itemBuilder: (context,index){
              return isLoading?
              SkeletonWidget(height: 35,width: 150,radius: 20,):
              InkWell(
                onTap: (){
                  onTap(index);
                },
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: AlignmentDirectional.centerStart,
                  children: [
                    Container(
                      height: 35,
                      decoration: AppDecorations.fillDecoration(20, selectedCategory==categories[index].id?AppStyle.primaryColor:AppStyle.lightGreyColor),
                      alignment: AlignmentDirectional.centerEnd,
                      padding: EdgeInsetsDirectional.only(end: 20,start: 40),
                      child: Text(
                        categories[index].name,
                        style: Theme.of(context).textTheme.bodyLarge!.copyWith(color: selectedCategory==categories[index].id?AppStyle.whiteColor:AppStyle.primaryColor,fontWeight: FontWeight.bold),
                      ),
                    ),
                    PositionedDirectional(
                      start: -10,
                      child: CachedImageWidget(
                        imageUrl:  categories[index].icon,
                        width: 40,
                        height: 40,
                        isCircular: true,
                      ),
                    ),
                  ],
                ),
              );
            },
            separatorBuilder: (context,index){
              return SizedBox(width: 20,);
            },
          )
      ),
    );
  }
}