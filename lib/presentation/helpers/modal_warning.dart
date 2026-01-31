part of 'helpers.dart';

void modalWarning(
  BuildContext context,
  String text,
  String errorStatus,
) {
  showDialog(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.black.withOpacity(0.5), // Softer barrier color
    builder: (context) => AlertDialog(
      backgroundColor: Colors.transparent, // Transparent background
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.0), // Modern rounded corners
      ),
      content: Container(
        decoration: BoxDecoration(
          color: Colors.grey[100], // Light grey background
          borderRadius: BorderRadius.circular(16.0),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1), // Soft shadow
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        height: MediaQuery.of(context).size.height * 0.30,
        width: MediaQuery.of(context).size.width * 0.90,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(
              Icons.warning_amber_rounded,
              color: Colors.orangeAccent, // Softer color for the icon
              size: 50,
            ),
            SizedBox(height: 15),
            TextFitsole(
              text: errorStatus,
              fontSize: 18,
              fontWeight: FontWeight.w600,
              textAlign: TextAlign.center,
              color: Colors.black87, // Clean and modern text color
            ),
            SizedBox(height: 10),
            TextFitsole(
              text: text,
              fontSize: 14,
              maxLines: 2,
              fontWeight: FontWeight.w400,
              textAlign: TextAlign.center,
              color: Colors.grey[700]!, // Neutral text color
            ),
            SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent, // Flat design button
                shadowColor: Colors.transparent, // No shadow
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.0),
                  side: BorderSide(
                      color: Colors.grey[300]!, width: 2), // Border color
                ),
                padding: EdgeInsets.symmetric(vertical: 12, horizontal: 20),
              ),
              child: Text(
                'Proceed',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87, // Consistent text color with modal
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
