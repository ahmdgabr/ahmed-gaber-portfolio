# Isolated Concurrency and Aggregate Stock Tests

Date: 2026-12-06  
Environment: disposable restore `EnterpriseSalesDB_TEST_TEMP`  
Source database: `EnterpriseSalesDB` (not modified)

## Test A — duplicate product lines exceed available stock

- Test order created only in disposable DB: OrderID 1502.
- ProductID: 11.
- Two order lines: 4 units + 4 units.
- Aggregate stock available across warehouses: 6 units.
- Sales order journal posted in the temporary database so the COGS procedure could be exercised.
- COGS procedure rejected the order with error 50076 (insufficient aggregate stock).
- No COGS journal entry was created for this test order.

**Expected:** reject total demand 8 when only 6 units are available.  
**Actual:** error 50076.  
**Result:** PASS.

This validates the COGS aggregate-availability guard. It is not an end-to-end stock deduction test for this synthetic order.

## Test B — concurrent payment attempts against one order balance

- Test order created only in disposable DB: OrderID 1503.
- Posted sales amount: 1,000.
- Two successful payment rows were created: PaymentID 502 and PaymentID 503.
- Each payment amount: 700.
- Two separate SQL connections issued the two payment procedures concurrently.
- PaymentID 502 was rejected with error 50045 (payment exceeds remaining order balance).
- PaymentID 503 posted successfully.
- Final posted-payment count for the order: 1.
- Final posted-payment total: 700.

**Expected:** both 700 payments must not post against a 1,000 balance.  
**Actual:** one payment posted, one rejected; posted total 700.  
**Result:** PASS.

This is a controlled two-connection concurrency test, not a high-volume stress or deadlock test.

## Cleanup and source integrity

The temporary test database was dropped after testing. The temporary backup and files were removed. The original `EnterpriseSalesDB` was confirmed ONLINE. No test rows or test journal entries were inserted into the original database.
