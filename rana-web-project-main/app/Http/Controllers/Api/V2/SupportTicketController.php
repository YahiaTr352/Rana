<?php

namespace App\Http\Controllers\Api\V2;

use App\Http\Resources\V2\TicketCollection;
use App\Http\Resources\V2\TicketRepliesCollection;
use Illuminate\Http\Request;
use App\Models\Ticket;
use App\Models\User;
use Auth;
use App\Models\TicketReply;
use App\Mail\SupportMailManager;
use Illuminate\Validation\Rule;
use Illuminate\Support\Facades\Validator;
use Mail;

class SupportTicketController extends Controller
{
    public function __construct() {
        // Staff Permission Check
        // $this->middleware(['permission:view_all_support_tickets'])->only('admin_index');
    }

    /**
     * Display a listing of the resource.
     *
     * @return \Illuminate\Http\Response
     */
    public function index(Request $request)
    {
        $tickets = Ticket::where('user_id', auth()->id())->orderBy('created_at', 'desc')->paginate($request->perPage ?? 12);
        return  new TicketCollection($tickets);
    }

    /**
     * Store a newly created resource in storage.
     *
     * @param  \Illuminate\Http\Request  $request
     * @return \Illuminate\Http\Response
     */
    public function store(Request $request)
    {
        $validator = Validator::make(
            $request->all(),
            [
                'subject' => 'required|string',
                'details' => 'required|string',
                'image' => 'sometimes|nullable|mimes:jpg,jpeg,png,svg,webp,gif',
                // 'filename' => Rule::when($request->image != null, 'required|string')
            ]
        );
        if ($validator->fails()) {
            //not validated input
            $error = $validator->errors()->first();
            return response()->json([
                'result' => false,
                'message' => translate($error),
            ]);
        }
        $ticket = new Ticket;
        $ticket->code = max(100000, (Ticket::latest()->first() != null ? Ticket::latest()->first()->code + 1 : 0)).date('s');
        $ticket->user_id = Auth::user()->id;
        $ticket->subject = $request->subject;
        $ticket->details = $request->details;
        $ticket->files = $request->attachments;
        if($request->image != null)
        {
            $file = resolve(FileUploadController::class)->image_upload($request);
            if($file->original['result'] == true)
            {
                $upload = $file->original['upload'];
                $ticket->files = $upload->id;
            }
            else
                return response()->json([
                    'result' => true,
                    'message' => translate('Something went wrong!'),
                ]);
        }

        if($ticket->save()){
            $this->send_support_mail_to_admin($ticket);
            return response()->json([
                'result' => true,
                'message' => translate('Ticket has been sent successfully'),
                'data' => ['ticket' => $ticket]
            ]);
        }
        else{
            return response()->json([
                'result' => true,
                'message' => translate('Something went wrong'),
                'data' => ['ticket' => $ticket]
            ]);
        }
    }

    /**
     * Display the specified resource.
     *
     * @param  int  $id
     * @return \Illuminate\Http\Response
     */
    public function show($id)
    {
        $ticket = Ticket::findOrFail($id);
        if(auth()->id() != $ticket->user_id)
            return response()->json([
                'result' => false,
                'message' => translate('You can only view your own tickets')
            ]);
        $ticket_replies = $ticket->ticketreplies;
        return response()->json([
            'result' => true,
            'data' => ['ticket_replies' => new TicketRepliesCollection($ticket_replies)]
        ]);
    }

    public function user_store(Request $request)
    {
        $validator = Validator::make(
            $request->all(),
            [
                'ticket_id' => 'required|exists:tickets,id',
                'reply' => 'required|string',
                'image' => 'sometimes|nullable|mimes:jpg,jpeg,png,svg,webp,gif',
            ]
        );
        if ($validator->fails()) {
            //not validated input
            $error = $validator->errors()->first();
            return response()->json([
                'result' => false,
                'message' => translate($error),
            ]);
        }
        $ticket_reply = new TicketReply;
        $ticket_reply->ticket_id = $request->ticket_id;
        $ticket_reply->user_id = Auth::user()->id;
        $ticket_reply->reply = $request->reply;
        $ticket_reply->files = $request->attachments;
        $ticket_reply->ticket->client_viewed = 0;
        if($request->image != null)
        {
            $file = resolve(FileUploadController::class)->image_upload($request);
            if($file->original['result'] == true)
            {
                $upload = $file->original['upload'];
                $ticket_reply->files = $upload->id;
            }
            else
                return response()->json([
                    'result' => false,
                    'message' => translate('Something went wrong'),
                ]);
        }
        $ticket_reply->ticket->save();

        if($ticket_reply->save()){
            $this->send_user_reply_mail_to_admin($ticket_reply->ticket, $ticket_reply->reply);
            return response()->json([
                'result' => true,
                'message' => translate('Reply Sent'),
                'data' => ['reply' => $ticket_reply]
            ]);
        }
        else{
            return response()->json([
                'result' => false,
                'message' => translate('Something went wrong!'),
            ]);
        }
    }

    public function send_user_reply_mail_to_admin($ticket, $reply)
    {
        $array['view'] = 'emails.support';
        $array['subject'] = translate('Support ticket Code is').':- '.$ticket->code;
        $array['from'] = env('MAIL_FROM_ADDRESS');
        $array['content'] = translate("Hi. Ticket $ticket->code has new reply. Please check the ticket.");
        $array['link'] = route('support_ticket.admin_show', encrypt($ticket->id));
        $array['sender'] = $ticket->user->name;
        $array['details'] = $reply;

        // dd($array);
        // dd(User::where('user_type', 'admin')->first()->email);
        try {
            Mail::to(User::where('user_type', 'admin')->first()->email)->send(new SupportMailManager($array));
        } catch (\Exception $e) {
            // dd($e->getMessage());
        }
    }


    public function send_support_mail_to_admin($ticket)
    {
        $array['view'] = 'emails.support';
        $array['subject'] = translate('Support ticket Code is').':- '.$ticket->code;
        $array['from'] = env('MAIL_FROM_ADDRESS');
        $array['content'] = translate('Hi. A ticket has been created. Please check the ticket.');
        $array['link'] = route('support_ticket.admin_show', encrypt($ticket->id));
        $array['sender'] = $ticket->user->name;
        $array['details'] = $ticket->details;

        // dd($array);
        // dd(User::where('user_type', 'admin')->first()->email);
        try {
            Mail::to(User::where('user_type', 'admin')->first()->email)->send(new SupportMailManager($array));
        } catch (\Exception $e) {
            // dd($e->getMessage());
        }
    }

    public function send_support_reply_email_to_user($ticket, $tkt_reply)
    {
        $array['view'] = 'emails.support';
        $array['subject'] = translate('Support ticket Code is').':- '.$ticket->code;
        $array['from'] = env('MAIL_FROM_ADDRESS');
        $array['content'] = translate('Hi. A ticket has been created. Please check the ticket.');
        $array['link'] = route('support_ticket.show', encrypt($ticket->id));
        $array['sender'] = $tkt_reply->user->name;
        $array['details'] = $tkt_reply->reply;

        try {
            Mail::to($ticket->user->email)->send(new SupportMailManager($array));
        } catch (\Exception $e) {
            //dd($e->getMessage());
        }
    }

    

    public function seller_store(Request $request)
    {
        $ticket_reply = new TicketReply;
        $ticket_reply->ticket_id = $request->ticket_id;
        $ticket_reply->user_id = $request->user_id;
        $ticket_reply->reply = $request->reply;
        $ticket_reply->files = $request->attachments;
        $ticket_reply->ticket->viewed = 0;
        $ticket_reply->ticket->status = 'pending';
        $ticket_reply->ticket->save();
        if($ticket_reply->save()){

            flash(translate('Reply has been sent successfully'))->success();
            return back();
        }
        else{
            flash(translate('Something went wrong'))->error();
        }
    }


    public function admin_show($id)
    {
        $ticket = Ticket::findOrFail(decrypt($id));
        $ticket->viewed = 1;
        $ticket->save();
        return view('backend.support.support_tickets.show', compact('ticket'));
    }

    /**
     * Show the form for editing the specified resource.
     *
     * @param  int  $id
     * @return \Illuminate\Http\Response
     */
    public function edit($id)
    {
        //
    }

    /**
     * Update the specified resource in storage.
     *
     * @param  \Illuminate\Http\Request  $request
     * @param  int  $id
     * @return \Illuminate\Http\Response
     */
    public function update(Request $request, $id)
    {
        //
    }

    /**
     * Remove the specified resource from storage.
     *
     * @param  int  $id
     * @return \Illuminate\Http\Response
     */
    public function destroy($id)
    {
        //
    }
}
