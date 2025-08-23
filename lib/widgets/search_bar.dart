// import 'dart:ui';
// import 'package:flutter/material.dart';
//
// class CustomSearchBar extends StatefulWidget {
//   final VoidCallback onClear;
//
//   CustomSearchBar({required this.onClear, Key? key}) : super(key: key);
//
//   @override
//   _SearchBarState createState() => _SearchBarState();
// }
//
// class _SearchBarState extends State<CustomSearchBar> {
//   final TextEditingController _searchController = TextEditingController();
//   final FocusNode _focusNode = FocusNode();
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: () => _focusNode.unfocus(),
//       child: SafeArea( // Add SafeArea to prevent overflow from system UI
//         child: Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
//           child: ClipRRect(
//             borderRadius: BorderRadius.circular(30),
//             child: BackdropFilter(
//               filter: ImageFilter.blur(sigmaX: 15.0, sigmaY: 15.0),
//               child: Container(
//                 constraints: BoxConstraints(maxHeight: 56), // Set a max height for the search bar
//                 decoration: BoxDecoration(
//                   gradient: LinearGradient(
//                     colors: [
//                       Colors.white.withOpacity(0.2),
//                       Colors.white.withOpacity(0.1),
//                     ],
//                     begin: Alignment.topLeft,
//                     end: Alignment.bottomRight,
//                   ),
//                   borderRadius: BorderRadius.circular(30),
//                   border: Border.all(color: Colors.white.withOpacity(0.4)),
//                   boxShadow: [
//                     BoxShadow(
//                       color: Colors.black.withOpacity(0.15),
//                       blurRadius: 10,
//                       offset: Offset(0, 5),
//                     ),
//                   ],
//                 ),
//                 child: TextField(
//                   controller: _searchController,
//                   focusNode: _focusNode,
//                   style: TextStyle(color: Colors.black87),
//                   decoration: InputDecoration(
//                     labelText: 'Search Articles',
//                     labelStyle: TextStyle(
//                       color: Colors.grey.shade800,
//                       fontWeight: FontWeight.w500,
//                     ),
//                     suffixIcon: IconButton(
//                       icon: Icon(Icons.clear, color: Colors.grey.shade600),
//                       onPressed: () {
//                         _searchController.clear();
//                         widget.onClear(); // Call the reset function when cleared
//                       },
//                     ),
//                     contentPadding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 14.0),
//                     border: InputBorder.none,
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   @override
//   void dispose() {
//     _searchController.dispose();
//     _focusNode.dispose();
//     super.dispose();
//   }
// }
