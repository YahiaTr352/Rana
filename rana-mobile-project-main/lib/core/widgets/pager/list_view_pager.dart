import 'package:rana/core/widgets/app_animation/item_animation.dart';
import 'package:flutter/material.dart';


class ListViewPager extends StatefulWidget {
  final int pageDataLimit;
  final int page;
  final List data;
  final Function onEndOfPage;
  final Function onRefresh;
  final Widget Function(int index) buildWidget;
  final ScrollController scrollController;
  final Widget shimmerWidget;
  final Widget separatorWidget;

  ListViewPager({
    required this.pageDataLimit,
    required this.page,
    required this.data,
    required this.scrollController,
    required this.onRefresh,
    required this.onEndOfPage,
    required this.buildWidget,
    required this.shimmerWidget,
    required this.separatorWidget,
  });

  @override
  _ListViewPagerState createState() => _ListViewPagerState();
}

class _ListViewPagerState extends State<ListViewPager> {

  int pagerItemCount(int page,{int extraItemCount=2}) {
    int count = widget.data.length%widget.pageDataLimit==0&&(page==(widget.data.length/widget.pageDataLimit))? widget.data.length+extraItemCount: widget.data.length;
    return count;
  }

  @override
  void initState() {
    widget.scrollController.addListener(() {
      if (widget.scrollController.offset >=
          widget.scrollController.position.maxScrollExtent &&
          !widget.scrollController.position.outOfRange) {
        if (widget.data.length % widget.pageDataLimit == 0) {
          widget.onEndOfPage();
        }
      }
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: ()async{
        widget.onRefresh();
      },
      child: SingleChildScrollView(
        controller: widget.scrollController,
        physics: AlwaysScrollableScrollPhysics(),
        child: ListView.separated(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemCount: pagerItemCount(widget.page),
          padding: EdgeInsets.symmetric(horizontal: 20,vertical: 15),
          clipBehavior: Clip.none,
          itemBuilder: (context,index){
            if(index < widget.data.length){
              return ItemAnimation(
                index: index,
                elementCount: pagerItemCount(widget.page),
                child: widget.buildWidget(index),
              );
            }else{
              if(widget.data.length%widget.pageDataLimit==0){
                return widget.shimmerWidget;
              }else{
                return const SizedBox();
              }
            }
          },
          separatorBuilder: (context,index){
            return widget.separatorWidget;
          },
        ),
      ),
      // child: AppListView(
      //   scrollController: widget.scrollController,
      //   itemsCount: pagerItemCount(widget.page),
      //   padding: EdgeInsets.symmetric(horizontal: 20,vertical: 15),
      //   separatorWidget: widget.separatorWidget,
      //   itemBuilder: (context,index){
      //     if(index < widget.data.length){
      //       return ItemAnimation(
      //         index: index,
      //         elementCount: pagerItemCount(widget.page),
      //         child: widget.buildWidget(index),
      //       );
      //     }else{
      //       if(widget.data.length%widget.pageDataLimit==0){
      //         return widget.shimmerWidget;
      //       }else{
      //         return const SizedBox();
      //       }
      //     }
      //   },
      // ),
    );
  }
}