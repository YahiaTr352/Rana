import 'package:rana/core/widgets/app_animation/item_animation.dart';
import 'package:rana/core/widgets/app_grid_view.dart';
import 'package:flutter/material.dart';

class GridViewPager extends StatefulWidget {
  final int page;
  final int pageDataLimit;
  final List data;
  final Function onEndOfPage;
  final Function onRefresh;
  final Widget Function(int index) buildWidget;
  final ScrollController scrollController;
  final Widget shimmerWidget;

  GridViewPager({
    required this.page,
    required this.pageDataLimit,
    required this.data,
    required this.scrollController,
    required this.onRefresh,
    required this.onEndOfPage,
    required this.buildWidget,
    required this.shimmerWidget,
  });

  @override
  _GridViewPagerState createState() => _GridViewPagerState();
}

class _GridViewPagerState extends State<GridViewPager> {

  int pagerItemCount(int page,{int extraItemCount=2}) {
    int count = widget.data.length%widget.pageDataLimit==0&&(page==(widget.data.length/widget.pageDataLimit))? widget.data.length+extraItemCount: widget.data.length;
    print('pager count $count');
    return count;
  }

  @override
  void initState() {
    widget.scrollController.addListener(() {
      if (widget.scrollController.offset >=
          widget.scrollController.position.maxScrollExtent &&
          !widget.scrollController.position.outOfRange) {
        print('pager hyyyyy ${widget.data.length} ${ widget.pageDataLimit} ${widget.data.length % widget.pageDataLimit == 0}');
        if (widget.data.length % widget.pageDataLimit == 0) {
          print('pager hyyyyy');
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
      child: AppGridView(
        scrollController: widget.scrollController,
        itemsCount: pagerItemCount(widget.page),
        crossAxisCount: 2,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        padding: EdgeInsets.symmetric(horizontal: 20,vertical: 15),
        itemBuilder: (context,index){
          if(index < widget.data.length){
            return ItemAnimation(
              index: index,
              elementCount: pagerItemCount(widget.page),
              child: widget.buildWidget(index),
            );
          }else{
            if(widget.data.length%widget.pageDataLimit==0){
              print('else $index');
              return widget.shimmerWidget;
            }else{
              return const SizedBox();
            }
          }
        },
      ),
    );
  }
}
