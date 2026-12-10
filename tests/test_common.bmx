' Shared test assertion helpers for MasterBlaster test suite.
' Callers must Import Pub.StdC for exit_().

Global Test_FailureCount = 0

Function Test_Fail(message$)
	Print "FAIL: " + message$
	Test_FailureCount = Test_FailureCount + 1
	exit_(1)
End Function

Function Test_AssertTrue(condition, message$)
	If Not condition Then
		Test_Fail(message$)
	EndIf
End Function

Function Test_AssertEqualInt(actual, expected, label$)
	If actual <> expected Then
		Test_Fail(label$ + ": expected " + expected + ", got " + actual)
	EndIf
End Function

Function Test_AssertEqualStr(actual$, expected$, label$)
	If actual$ <> expected$ Then
		Test_Fail(label$ + ": expected '" + expected$ + "', got '" + actual$ + "'")
	EndIf
End Function
