1) 
1.with the seed all people are the same, without they are different
2.location.coordinates, latitude, login.uuid
3.int and string
4.the filter still works, and the result is still the same
5.so app cannot know when data ends
2) 
1.it crashes, double.parse(value.toString())
2.ignoring keys we do not need keeps the model small and simple, the app does not break when the API adds new fields, we also never copy private data like passwords and hashes into our app
3) 
1. pull to refresh changes seed because user wants new people
2. randomuser.me has no endpoint to get one person by id, and the list already contains everything we show
4) 
1. theme belongs in shared_preferences, because it is one small value, login token does not belong there, because it is secret and preferences aren't encrypted
2. getter reads a key that nobody saved, gets null and returns the default
3. values are stored in an XML file called FlutterSharedPreferences.xml
4. after uninstalling and installing again, all settings are gone
5) 
1. text O'Brien is put directly into the SQL string, the quote breaks the query and it gives a syntax error
2. app fails with "no such column" because onCreate runs only when the database file does not exist, old file keeps the old table
3. table stores the whole person because the API cannot return one person by id, and favourites must work without internet
4. result of SELECT nat, COUNT(*) FROM favourites GROUP BY nat: (paste your own result from App Inspection here.)