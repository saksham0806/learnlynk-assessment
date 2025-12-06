## Stripe Answer

First, Id create a backend api point that initializes a Stripe Checkout Session. Id give the price and success URL as json file, also ill add application_id into the session's metadata object so it stays know through the transaction. Ill also save a record in database marked as 'pending' just so we can verify later.

On the frontend, Ill simply redirect the user to the URL Stripe provides. For security, I will set up a webhook to listen for the checkout.session.completed event. Once Stripe hits that endpoint, I’d verify the signature, pull the application_id from the metadata, and finally update the application's status to 'paid' and move it to the next stage.

## Tools I used

 - Used my own supabase acc to test the api
 - Used AI to debug an nextjs error i couldnt figur out
