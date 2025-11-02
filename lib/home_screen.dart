
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Currency list and state variables
  final List<String> _currencies = ['NGN', 'USD', 'EUR'];
  String _fromCurrency = 'USD';
  String _toCurrency = 'EUR';
  
  // Controllers for input and result
  final TextEditingController _amountController = TextEditingController();
  String _convertedAmount = '';
  // controller for the read-only converted amount field
  final TextEditingController _resultController = TextEditingController();
  // online app state
  bool _isLoading = false;

  // Fetch latest rate from exchangerate.host
  Future<double> _fetchLatestRate(String from, String to) async {
    final uri = Uri.parse('https://api.exchangerate.host/convert?from=$from&to=$to');
    final res = await http.get(uri);
    if (res.statusCode != 200) throw Exception('Failed to fetch rate');
    final data = jsonDecode(res.body);
    final rate = (data['info']?['rate'] ?? data['result']) ?? 0.0;
    return (rate as num).toDouble();
  }



  // Convert the amount using online rates
  Future<void> _convertCurrency() async {
    // prevent converting when user chooses the same currency
    if (_fromCurrency == _toCurrency) {
      // clear any previous result
      setState(() {
        _convertedAmount = '';
        _resultController.text = '';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select two different currencies')),
      );
      return;
    }

    if (_amountController.text.isEmpty) return;

    try {
      final amount = double.parse(_amountController.text);

      setState(() => _isLoading = true);

      final rate = await _fetchLatestRate(_fromCurrency, _toCurrency);
      final result = amount * rate;



      setState(() {
        _convertedAmount = result.toStringAsFixed(2);
        _resultController.text = '$_convertedAmount $_toCurrency';
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Conversion failed: ${e.toString()}')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }




  @override
  void dispose() {
    _amountController.dispose();
    _resultController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text('Currency Converter'),
        titleTextStyle: const TextStyle(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
            const SizedBox(height: 20),
            
            // Amount input field
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Enter Amount',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Currency selection row
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('From', style: TextStyle(fontSize: 16)),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: DropdownButton<String>(
                          value: _fromCurrency,
                          isExpanded: true,
                          underline: const SizedBox(),
                          items: _currencies.map((String currency) {
                            return DropdownMenuItem<String>(
                              value: currency,
                              child: Text(currency),
                            );
                          }).toList(),
                          onChanged: (String? newValue) {
                            if (newValue != null) {
                              setState(() {
                                _fromCurrency = newValue;
                                _convertedAmount = '';
                              });
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Swap button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: IconButton(
                    icon: const Icon(Icons.swap_horiz),
                    onPressed: () {
                      setState(() {
                        final temp = _fromCurrency;
                        _fromCurrency = _toCurrency;
                        _toCurrency = temp;
                        _convertedAmount = '';
                      });
                    },
                  ),
                ),
                
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('To', style: TextStyle(fontSize: 16)),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: DropdownButton<String>(
                          value: _toCurrency,
                          isExpanded: true,
                          underline: const SizedBox(),
                          items: _currencies.map((String currency) {
                            return DropdownMenuItem<String>(
                              value: currency,
                              child: Text(currency),
                            );
                          }).toList(),
                          onChanged: (String? newValue) {
                            if (newValue != null) {
                              setState(() {
                                _toCurrency = newValue;
                                _convertedAmount = '';
                              });
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            
            // Convert button
            ElevatedButton(
              onPressed: _isLoading ? null : _convertCurrency,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isLoading
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text('Convert', style: TextStyle(fontSize: 18)),
            ),
            
            const SizedBox(height: 24),
            
            // Read-only converted amount field
            const SizedBox(height: 16),
            TextField(
              controller: _resultController,
              readOnly: true,
              decoration: InputDecoration(
                labelText: 'Converted Amount',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              ),
            ),

            ],
          ),
        ),
      ),
    );
  }
}