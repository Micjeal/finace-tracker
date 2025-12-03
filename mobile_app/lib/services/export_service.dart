import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'data_service.dart';
import 'currency_service.dart';

class ExportService {
  static Future<void> exportToCSV() async {
    final transactions = await DataService.getTransactions();
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/transactions.csv');
    
    final csvContent = StringBuffer();
    csvContent.writeln('Date,Description,Amount,Category,Currency,Type');
    
    for (final transaction in transactions) {
      final formattedDate = '${transaction.date.year}-${transaction.date.month.toString().padLeft(2, '0')}-${transaction.date.day.toString().padLeft(2, '0')}';
      csvContent.writeln('$formattedDate,"${transaction.description}",${transaction.amount},"${transaction.category}",${transaction.currency},${transaction.type}');
    }
    
    await file.writeAsString(csvContent.toString());
    await Share.shareXFiles([XFile(file.path)], text: 'Transaction Export - CSV');
  }

  static Future<void> exportToOFX() async {
    final transactions = await DataService.getTransactions();
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/transactions.ofx');
    
    final now = DateTime.now();
    final serverTime = '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}120000';
    
    final ofxContent = StringBuffer();
    ofxContent.writeln('OFXHEADER:100');
    ofxContent.writeln('DATA:OFXSGML');
    ofxContent.writeln('VERSION:102');
    ofxContent.writeln('SECURITY:NONE');
    ofxContent.writeln('ENCODING:USASCII');
    ofxContent.writeln('CHARSET:1252');
    ofxContent.writeln('COMPRESSION:NONE');
    ofxContent.writeln('OLDFILEUID:NONE');
    ofxContent.writeln('NEWFILEUID:NONE');
    ofxContent.writeln('');
    ofxContent.writeln('<OFX>');
    ofxContent.writeln('<SIGNONMSGSRSV1>');
    ofxContent.writeln('<SONRS>');
    ofxContent.writeln('<STATUS>');
    ofxContent.writeln('<CODE>0');
    ofxContent.writeln('<SEVERITY>INFO');
    ofxContent.writeln('</STATUS>');
    ofxContent.writeln('<DTSERVER>$serverTime');
    ofxContent.writeln('<LANGUAGE>ENG');
    ofxContent.writeln('</SONRS>');
    ofxContent.writeln('</SIGNONMSGSRSV1>');
    ofxContent.writeln('<BANKMSGSRSV1>');
    ofxContent.writeln('<STMTTRNRS>');
    ofxContent.writeln('<TRNUID>1');
    ofxContent.writeln('<STATUS>');
    ofxContent.writeln('<CODE>0');
    ofxContent.writeln('<SEVERITY>INFO');
    ofxContent.writeln('</STATUS>');
    ofxContent.writeln('<STMTRS>');
    ofxContent.writeln('<CURDEF>USD');
    ofxContent.writeln('<BANKACCTFROM>');
    ofxContent.writeln('<BANKID>123456789');
    ofxContent.writeln('<ACCTID>123456789123456789');
    ofxContent.writeln('<ACCTTYPE>CHECKING');
    ofxContent.writeln('</BANKACCTFROM>');
    ofxContent.writeln('<BANKTRANLIST>');
    
    if (transactions.isNotEmpty) {
      final startDate = transactions.map((t) => t.date).reduce((a, b) => a.isBefore(b) ? a : b);
      final endDate = transactions.map((t) => t.date).reduce((a, b) => a.isAfter(b) ? a : b);
      
      ofxContent.writeln('<DTSTART>${startDate.year}${startDate.month.toString().padLeft(2, '0')}${startDate.day.toString().padLeft(2, '0')}120000');
      ofxContent.writeln('<DTEND>${endDate.year}${endDate.month.toString().padLeft(2, '0')}${endDate.day.toString().padLeft(2, '0')}120000');
      
      for (final transaction in transactions) {
        final transactionDate = '${transaction.date.year}${transaction.date.month.toString().padLeft(2, '0')}${transaction.date.day.toString().padLeft(2, '0')}120000';
        final transactionType = transaction.amount < 0 ? 'DEBIT' : 'CREDIT';
        
        ofxContent.writeln('<STMTTRN>');
        ofxContent.writeln('<TRNTYPE>$transactionType');
        ofxContent.writeln('<DTPOSTED>$transactionDate');
        ofxContent.writeln('<TRNAMT>${transaction.amount}');
        ofxContent.writeln('<FITID>${transaction.id}');
        ofxContent.writeln('<NAME>${transaction.description}');
        ofxContent.writeln('</STMTTRN>');
      }
    }
    
    ofxContent.writeln('</BANKTRANLIST>');
    ofxContent.writeln('</STMTRS>');
    ofxContent.writeln('</STMTTRNRS>');
    ofxContent.writeln('</BANKMSGSRSV1>');
    ofxContent.writeln('</OFX>');
    
    await file.writeAsString(ofxContent.toString());
    await Share.shareXFiles([XFile(file.path)], text: 'Transaction Export - OFX');
  }
}